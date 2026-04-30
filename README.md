# AI Usage

## All AI interactions were with claude model sonnet 4.5

1. I after generating the skeleton of the frontend using built in flutter functionality I used Claude to create a skeleton for the FastAPI backend. This was simple to verify it's correctness as I've worked with FastAPI before, so it handled chore tasks.

2. I used AI to debug connection to the external supabase DB and figure out the best strategy for attaching the key to the project (ended up just using .env)

3. I used AI to generate straightforward endpoints that I could easily verify, like get on venues/reviews and posts for new review or venues.

4. I used AI to brainstorm how to appraoach the review summary endpoint/query. Since it is a dynamic where clause I was somewhat unsure of how to protect it from injection as it was not possible in the same way as the other queries. However, I tested and approach that I got from claude that checks for user input then adds predetermined text to the query to ensure safe use.

5. My experience is mainly in Typescript for frontend, so Claude was a good tool for speeding up my learning in flutter. I presented it with how I would think of or approach something in Typescript and it showed the relavant ideas in flutter/dart. I then manually tested any code snippets from this that I used. Additionally, as I read flutter's very well made documentation I cross referenced concepts that Claude models helped me learn. It was espeically helpful for understanding the dictionary approach for api responses that is standard for fluttter.

6. I used AI to generate a gitignore to ensure project secret safety

7. Finally, I used AI to double check my index selection after adding them to my DB
