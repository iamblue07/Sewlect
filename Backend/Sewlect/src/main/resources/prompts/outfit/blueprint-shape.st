Each blueprint is a list of garment slots. Each slot has:
- role: exactly one of TOP, BOTTOM, FULL_BODY, FOOTWEAR, OUTERWEAR, ACCESSORY (use these exact names)
- description: a short natural-language description of what that slot should look like

Shape rules for every blueprint:
- Either TOP and BOTTOM together, or FULL_BODY alone — never combine FULL_BODY with TOP or BOTTOM, and never include only one of TOP/BOTTOM without the other
- FOOTWEAR is always required
- OUTERWEAR and ACCESSORY are optional
- Each role may appear at most once per blueprint
