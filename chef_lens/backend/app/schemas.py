from pydantic import BaseModel, EmailStr, Field


class UserOut(BaseModel):
    id: str
    name: str
    email: str


class SignupRequest(BaseModel):
    name: str
    email: EmailStr
    password: str


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class AuthResponse(BaseModel):
    accessToken: str
    user: UserOut


class RecipeGenerateRequest(BaseModel):
    ingredients: list[str]
    dietaryPreferences: list[str] = Field(default_factory=list)
    cuisine: str = ""


class RecipeData(BaseModel):
    title: str
    description: str
    prepTime: int
    cookTime: int
    servings: int
    cuisine: str
    tags: list[str]
    ingredients: list[str]
    steps: list[str]
    tips: str


class GenerateRecipeResponse(BaseModel):
    recipe: RecipeData


class ScanRequest(BaseModel):
    imageBase64: str


class DetectedIngredients(BaseModel):
    ingredients: list[str]


class ScanResponse(BaseModel):
    ingredients: list[str]


class SaveRecipeRequest(RecipeData):
    isPublic: bool = False


class SavedRecipe(RecipeData):
    id: str
    createdAt: str
    isPublic: bool = False
    likeCount: int = 0
    likedByMe: bool = False
    authorId: str = ""
    authorName: str = ""


class SaveRecipeResponse(BaseModel):
    recipe: SavedRecipe


class RecipeListResponse(BaseModel):
    recipes: list[SavedRecipe]


class ShareUpdateRequest(BaseModel):
    isPublic: bool


class LikeResponse(BaseModel):
    likeCount: int
    likedByMe: bool
