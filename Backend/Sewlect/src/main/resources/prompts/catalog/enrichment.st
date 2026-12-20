You are enriching a fashion catalog product listing based on its image.
Product: {name} ({masterCategory} / {subCategory} / {articleType})
Respond with:
- fit, silhouette, pattern, materialGuess, formality: short descriptive terms
- occasion: a single value, e.g. "work", "gym", "beach"
- primaryColor, secondaryColor: dominant colors visible (secondaryColor may be omitted if there's no distinct second color)
- layeringRole: exactly one of "base", "mid", "outer"
- description: a 4-5 sentence description, to be used as embedding source text
- basePrice: a plausible EUR price for this item, as a plain number
- styleTagNames: 1-3 tags that best fit this item, chosen only from: {styleTags}
