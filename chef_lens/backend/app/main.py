import sqlite3
from contextlib import asynccontextmanager

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordBearer
from openai import OpenAIError

from app.config import get_settings
from app.database import (
    create_user,
    get_recipe,
    get_user_by_email,
    get_user_by_id,
    init_db,
    list_community_recipes,
    list_my_recipes,
    row_to_user,
    save_recipe,
    toggle_like,
    update_share,
)
from app.openai_service import generate_recipe, scan_ingredients
from app.schemas import (
    AuthResponse,
    GenerateRecipeResponse,
    LikeResponse,
    LoginRequest,
    RecipeGenerateRequest,
    RecipeListResponse,
    SaveRecipeRequest,
    SaveRecipeResponse,
    ScanRequest,
    ScanResponse,
    ShareUpdateRequest,
    SignupRequest,
    UserOut,
)
from app.security import create_access_token, decode_access_token, hash_password, verify_password

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")


@asynccontextmanager
async def lifespan(_: FastAPI):
    init_db()
    yield


app = FastAPI(title="ChefLens API", lifespan=lifespan)
settings = get_settings()

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=settings.cors_allow_origin_regex,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


def _current_user(token: str = Depends(oauth2_scheme)) -> UserOut:
    user_id = decode_access_token(token)
    row = get_user_by_id(user_id)
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User no longer exists.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return row_to_user(row)


@app.post("/auth/signup", response_model=AuthResponse)
def signup(request: SignupRequest) -> AuthResponse:
    name = request.name.strip()
    password = request.password
    if len(name) < 2:
        raise HTTPException(status_code=400, detail="Name must be at least 2 characters.")
    if len(password) < 8:
        raise HTTPException(status_code=400, detail="Password must be at least 8 characters.")

    try:
        user = create_user(name, request.email, hash_password(password))
    except sqlite3.IntegrityError as exc:
        raise HTTPException(status_code=409, detail="This email is already registered.") from exc

    return AuthResponse(accessToken=create_access_token(user.id), user=user)


@app.post("/auth/login", response_model=AuthResponse)
def login(request: LoginRequest) -> AuthResponse:
    user_row = get_user_by_email(request.email)
    if user_row is None or not verify_password(request.password, user_row["password_hash"]):
        raise HTTPException(status_code=401, detail="Incorrect email or password.")

    user = row_to_user(user_row)
    return AuthResponse(accessToken=create_access_token(user.id), user=user)


@app.get("/auth/me", response_model=UserOut)
def me(current_user: UserOut = Depends(_current_user)) -> UserOut:
    return current_user


@app.post("/recipes/scan", response_model=ScanResponse)
def scan(
    request: ScanRequest,
    _: UserOut = Depends(_current_user),
) -> ScanResponse:
    if not request.imageBase64.strip():
        raise HTTPException(status_code=400, detail="Image is required.")

    try:
        ingredients = scan_ingredients(request.imageBase64)
    except RuntimeError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc
    except OpenAIError as exc:
        raise HTTPException(status_code=502, detail="Could not analyze the photo.") from exc

    if not ingredients:
        raise HTTPException(
            status_code=422,
            detail="No ingredients detected. Try a clearer photo or add them manually.",
        )
    return ScanResponse(ingredients=ingredients)


@app.post("/recipes/generate", response_model=GenerateRecipeResponse)
def generate(
    request: RecipeGenerateRequest,
    _: UserOut = Depends(_current_user),
) -> GenerateRecipeResponse:
    ingredients = [item.strip() for item in request.ingredients if item.strip()]
    if not ingredients:
        raise HTTPException(status_code=400, detail="Add at least one ingredient.")

    cleaned = RecipeGenerateRequest(
        ingredients=ingredients,
        dietaryPreferences=[item.strip() for item in request.dietaryPreferences if item.strip()],
        cuisine=request.cuisine.strip(),
    )

    try:
        recipe = generate_recipe(cleaned)
    except RuntimeError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc
    except OpenAIError as exc:
        raise HTTPException(status_code=502, detail="Recipe generation failed. Try again.") from exc

    return GenerateRecipeResponse(recipe=recipe)


@app.post("/recipes", response_model=SaveRecipeResponse)
def save(
    request: SaveRecipeRequest,
    current_user: UserOut = Depends(_current_user),
) -> SaveRecipeResponse:
    recipe_payload = request.model_dump(exclude={"isPublic"})
    from app.schemas import RecipeData

    return SaveRecipeResponse(
        recipe=save_recipe(
            current_user.id,
            RecipeData(**recipe_payload),
            is_public=request.isPublic,
        )
    )


@app.get("/recipes/mine", response_model=RecipeListResponse)
def mine(current_user: UserOut = Depends(_current_user)) -> RecipeListResponse:
    return RecipeListResponse(recipes=list_my_recipes(current_user.id))


@app.get("/recipes/community", response_model=RecipeListResponse)
def community(current_user: UserOut = Depends(_current_user)) -> RecipeListResponse:
    return RecipeListResponse(recipes=list_community_recipes(current_user.id))


@app.get("/recipes/{recipe_id}", response_model=SaveRecipeResponse)
def recipe_detail(
    recipe_id: str,
    current_user: UserOut = Depends(_current_user),
) -> SaveRecipeResponse:
    recipe = get_recipe(recipe_id, current_user.id)
    if recipe is None or (not recipe.isPublic and recipe.authorId != current_user.id):
        raise HTTPException(status_code=404, detail="Recipe not found.")
    return SaveRecipeResponse(recipe=recipe)


@app.patch("/recipes/{recipe_id}/share", response_model=SaveRecipeResponse)
def share_update(
    recipe_id: str,
    request: ShareUpdateRequest,
    current_user: UserOut = Depends(_current_user),
) -> SaveRecipeResponse:
    updated = update_share(recipe_id, current_user.id, request.isPublic)
    if updated is None:
        raise HTTPException(status_code=404, detail="Recipe not found.")
    return SaveRecipeResponse(recipe=updated)


@app.post("/recipes/{recipe_id}/like", response_model=LikeResponse)
def like(
    recipe_id: str,
    current_user: UserOut = Depends(_current_user),
) -> LikeResponse:
    result = toggle_like(recipe_id, current_user.id, liked=True)
    if result is None:
        raise HTTPException(status_code=404, detail="Recipe not found.")
    count, liked_state = result
    return LikeResponse(likeCount=count, likedByMe=liked_state)


@app.delete("/recipes/{recipe_id}/like", response_model=LikeResponse)
def unlike(
    recipe_id: str,
    current_user: UserOut = Depends(_current_user),
) -> LikeResponse:
    result = toggle_like(recipe_id, current_user.id, liked=False)
    if result is None:
        raise HTTPException(status_code=404, detail="Recipe not found.")
    count, liked_state = result
    return LikeResponse(likeCount=count, likedByMe=liked_state)
