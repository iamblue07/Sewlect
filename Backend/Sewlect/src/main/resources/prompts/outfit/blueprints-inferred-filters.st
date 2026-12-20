A user is looking for outfit ideas based on the following free-text request, with no profile
constraints applied - infer who the outfit is for and their budget directly from the request itself:
<request>
{request}
</request>

{requestRules}
Propose up to {maxBlueprints} alternative outfit blueprints for this request (fewer is fine if only one shape makes sense).
{blueprintShape}
Also infer, from the request alone:
- genders: which of these categories the outfit is intended for - Men, Women, Boys, Girls, Unisex (use these exact names, pick one or more; if nothing in the request suggests a specific audience, use all five)
- budget: a single number for the user's implied spending limit for the whole outfit, in EUR, if the request mentions or implies one (e.g. "under $100", "cheap", "budget-friendly" all imply a number); omit this field entirely if no budget is implied
{outfitRules}
{relaxation}