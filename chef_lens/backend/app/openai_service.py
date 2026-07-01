from openai import OpenAI, OpenAIError

from app.config import get_settings
from app.schemas import DetectedIngredients, RecipeData, RecipeGenerateRequest


def _client() -> OpenAI:
    settings = get_settings()
    if not settings.openai_api_key:
        raise RuntimeError("OPENAI_API_KEY is not configured.")
    return OpenAI(api_key=settings.openai_api_key)


def generate_recipe(request: RecipeGenerateRequest) -> RecipeData:
    settings = get_settings()
    client = _client()
    response = client.responses.parse(
        model=settings.openai_model,
        input=[
            {
                "role": "system",
                "content": (
                    "You are ChefLens, a practical recipe assistant. "
                    "Create one realistic recipe from the user's ingredients. "
                    "Prefer common pantry additions, keep the recipe safe to cook, "
                    "and return concise, specific cooking steps."
                ),
            },
            {
                "role": "user",
                "content": (
                    "Ingredients: "
                    + ", ".join(request.ingredients)
                    + "\nDietary preferences: "
                    + (", ".join(request.dietaryPreferences) or "none")
                    + "\nCuisine: "
                    + (request.cuisine or "any")
                ),
            },
        ],
        text_format=RecipeData,
    )

    if response.output_parsed is None:
        raise OpenAIError("OpenAI did not return a recipe.")
    return response.output_parsed


def scan_ingredients(image_base64: str) -> list[str]:
    settings = get_settings()
    client = _client()

    data_url = _as_data_url(image_base64)

    response = client.responses.parse(
        model=settings.openai_vision_model,
        input=[
            {
                "role": "system",
                "content": (
                    "You are ChefLens vision. Identify edible food ingredients visible "
                    "in the photo of a fridge or pantry. Return only ingredient names "
                    "(no quantities, no packaging, no duplicates). Use simple common "
                    "names a home cook would use, lowercase. Skip items you cannot "
                    "identify with reasonable confidence."
                ),
            },
            {
                "role": "user",
                "content": [
                    {
                        "type": "input_text",
                        "text": "List the ingredients you can see in this image.",
                    },
                    {"type": "input_image", "image_url": data_url},
                ],
            },
        ],
        text_format=DetectedIngredients,
    )

    parsed = response.output_parsed
    if parsed is None:
        raise OpenAIError("OpenAI did not return ingredients.")

    seen: set[str] = set()
    cleaned: list[str] = []
    for item in parsed.ingredients:
        name = item.strip().lower()
        if not name or name in seen:
            continue
        seen.add(name)
        cleaned.append(name)
    return cleaned


def _as_data_url(image_base64: str) -> str:
    payload = image_base64.strip()
    if payload.startswith("data:"):
        return payload
    return f"data:image/jpeg;base64,{payload}"
