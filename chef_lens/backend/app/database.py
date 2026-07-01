from __future__ import annotations

import json
import sqlite3
import uuid
from datetime import datetime, timezone

from app.config import get_settings
from app.schemas import RecipeData, SavedRecipe, UserOut


def _connect() -> sqlite3.Connection:
    connection = sqlite3.connect(get_settings().database_path)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA foreign_keys = ON")
    return connection


def init_db() -> None:
    with _connect() as db:
        db.executescript(
            """
            CREATE TABLE IF NOT EXISTS users (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                email TEXT NOT NULL UNIQUE,
                password_hash TEXT NOT NULL,
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS recipes (
                id TEXT PRIMARY KEY,
                user_id TEXT NOT NULL,
                title TEXT NOT NULL,
                description TEXT NOT NULL,
                prep_time INTEGER NOT NULL,
                cook_time INTEGER NOT NULL,
                servings INTEGER NOT NULL,
                cuisine TEXT NOT NULL,
                tags_json TEXT NOT NULL,
                ingredients_json TEXT NOT NULL,
                steps_json TEXT NOT NULL,
                tips TEXT NOT NULL,
                created_at TEXT NOT NULL,
                is_public INTEGER NOT NULL DEFAULT 0,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            );

            CREATE TABLE IF NOT EXISTS recipe_likes (
                recipe_id TEXT NOT NULL,
                user_id TEXT NOT NULL,
                created_at TEXT NOT NULL,
                PRIMARY KEY (recipe_id, user_id),
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            );

            CREATE INDEX IF NOT EXISTS idx_recipes_public_created
                ON recipes (is_public, created_at);
            """
        )

        existing = {row["name"] for row in db.execute("PRAGMA table_info(recipes)")}
        if "is_public" not in existing:
            db.execute("ALTER TABLE recipes ADD COLUMN is_public INTEGER NOT NULL DEFAULT 0")


def create_user(name: str, email: str, password_hash: str) -> UserOut:
    user_id = str(uuid.uuid4())
    created_at = _now()
    with _connect() as db:
        db.execute(
            """
            INSERT INTO users (id, name, email, password_hash, created_at)
            VALUES (?, ?, ?, ?, ?)
            """,
            (user_id, name.strip(), email.strip().lower(), password_hash, created_at),
        )
    return UserOut(id=user_id, name=name.strip(), email=email.strip().lower())


def get_user_by_email(email: str) -> sqlite3.Row | None:
    with _connect() as db:
        return db.execute(
            "SELECT * FROM users WHERE email = ?",
            (email.strip().lower(),),
        ).fetchone()


def get_user_by_id(user_id: str) -> sqlite3.Row | None:
    with _connect() as db:
        return db.execute("SELECT * FROM users WHERE id = ?", (user_id,)).fetchone()


def row_to_user(row: sqlite3.Row) -> UserOut:
    return UserOut(id=row["id"], name=row["name"], email=row["email"])


def save_recipe(user_id: str, recipe: RecipeData, is_public: bool = False) -> SavedRecipe:
    recipe_id = str(uuid.uuid4())
    created_at = _now()
    with _connect() as db:
        db.execute(
            """
            INSERT INTO recipes (
                id, user_id, title, description, prep_time, cook_time, servings,
                cuisine, tags_json, ingredients_json, steps_json, tips, created_at, is_public
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                recipe_id,
                user_id,
                recipe.title,
                recipe.description,
                recipe.prepTime,
                recipe.cookTime,
                recipe.servings,
                recipe.cuisine,
                _dump(recipe.tags),
                _dump(recipe.ingredients),
                _dump(recipe.steps),
                recipe.tips,
                created_at,
                1 if is_public else 0,
            ),
        )
        author_name = _author_name(db, user_id)

    return SavedRecipe(
        id=recipe_id,
        createdAt=created_at,
        isPublic=is_public,
        likeCount=0,
        likedByMe=False,
        authorId=user_id,
        authorName=author_name,
        **recipe.model_dump(),
    )


def list_my_recipes(user_id: str) -> list[SavedRecipe]:
    with _connect() as db:
        rows = db.execute(
            """
            SELECT r.*, u.name AS author_name,
                   (SELECT COUNT(*) FROM recipe_likes WHERE recipe_id = r.id) AS like_count,
                   EXISTS(
                       SELECT 1 FROM recipe_likes WHERE recipe_id = r.id AND user_id = ?
                   ) AS liked_by_me
            FROM recipes r
            JOIN users u ON u.id = r.user_id
            WHERE r.user_id = ?
            ORDER BY r.created_at DESC
            """,
            (user_id, user_id),
        ).fetchall()
        return [_row_to_saved(row) for row in rows]


def list_community_recipes(viewer_id: str, limit: int = 50) -> list[SavedRecipe]:
    with _connect() as db:
        rows = db.execute(
            """
            SELECT r.*, u.name AS author_name,
                   (SELECT COUNT(*) FROM recipe_likes WHERE recipe_id = r.id) AS like_count,
                   EXISTS(
                       SELECT 1 FROM recipe_likes WHERE recipe_id = r.id AND user_id = ?
                   ) AS liked_by_me
            FROM recipes r
            JOIN users u ON u.id = r.user_id
            WHERE r.is_public = 1
            ORDER BY r.created_at DESC
            LIMIT ?
            """,
            (viewer_id, limit),
        ).fetchall()
        return [_row_to_saved(row) for row in rows]


def get_recipe(recipe_id: str, viewer_id: str) -> SavedRecipe | None:
    with _connect() as db:
        row = db.execute(
            """
            SELECT r.*, u.name AS author_name,
                   (SELECT COUNT(*) FROM recipe_likes WHERE recipe_id = r.id) AS like_count,
                   EXISTS(
                       SELECT 1 FROM recipe_likes WHERE recipe_id = r.id AND user_id = ?
                   ) AS liked_by_me
            FROM recipes r
            JOIN users u ON u.id = r.user_id
            WHERE r.id = ?
            """,
            (viewer_id, recipe_id),
        ).fetchone()
    return _row_to_saved(row) if row is not None else None


def update_share(recipe_id: str, owner_id: str, is_public: bool) -> SavedRecipe | None:
    with _connect() as db:
        cur = db.execute(
            "UPDATE recipes SET is_public = ? WHERE id = ? AND user_id = ?",
            (1 if is_public else 0, recipe_id, owner_id),
        )
        if cur.rowcount == 0:
            return None
    return get_recipe(recipe_id, owner_id)


def toggle_like(recipe_id: str, user_id: str, liked: bool) -> tuple[int, bool] | None:
    with _connect() as db:
        exists = db.execute(
            "SELECT 1 FROM recipes WHERE id = ? AND (is_public = 1 OR user_id = ?)",
            (recipe_id, user_id),
        ).fetchone()
        if exists is None:
            return None
        if liked:
            db.execute(
                """
                INSERT OR IGNORE INTO recipe_likes (recipe_id, user_id, created_at)
                VALUES (?, ?, ?)
                """,
                (recipe_id, user_id, _now()),
            )
        else:
            db.execute(
                "DELETE FROM recipe_likes WHERE recipe_id = ? AND user_id = ?",
                (recipe_id, user_id),
            )
        count = db.execute(
            "SELECT COUNT(*) AS c FROM recipe_likes WHERE recipe_id = ?",
            (recipe_id,),
        ).fetchone()["c"]
    return count, liked


def _author_name(db: sqlite3.Connection, user_id: str) -> str:
    row = db.execute("SELECT name FROM users WHERE id = ?", (user_id,)).fetchone()
    return row["name"] if row else ""


def _row_to_saved(row: sqlite3.Row) -> SavedRecipe:
    return SavedRecipe(
        id=row["id"],
        createdAt=row["created_at"],
        title=row["title"],
        description=row["description"],
        prepTime=row["prep_time"],
        cookTime=row["cook_time"],
        servings=row["servings"],
        cuisine=row["cuisine"],
        tags=_load(row["tags_json"]),
        ingredients=_load(row["ingredients_json"]),
        steps=_load(row["steps_json"]),
        tips=row["tips"],
        isPublic=bool(row["is_public"]),
        likeCount=int(row["like_count"] if "like_count" in row.keys() else 0),
        likedByMe=bool(row["liked_by_me"] if "liked_by_me" in row.keys() else 0),
        authorId=row["user_id"],
        authorName=row["author_name"] if "author_name" in row.keys() else "",
    )


def _load(value: str) -> list[str]:
    try:
        decoded = json.loads(value)
    except json.JSONDecodeError:
        return []
    return [str(item) for item in decoded] if isinstance(decoded, list) else []


def _dump(value: list[str]) -> str:
    return json.dumps(value, ensure_ascii=True)


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()
