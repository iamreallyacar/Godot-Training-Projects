# Code Quality Checking

1. Functions ordering within a file
2. Line spacing separating blocks of code within a function for cleanliness
3. Comments above functions to explain what they do
4. Comments above each block of code within a function to explain what they do
5. Function and variable names are specific, clear, not generic, and gives a clear idea of what it is used for

# Documentation Quality Checking

1. Ideas are neatly separated into appropriate files
2. Ideas within a file are organized in a logical order
3. Terminology is consistent across the documentation
4. Features only describe what the player experiences
5. Implementation holds requirements and decision notes only; it doesn't describe what the code already says (function behaviour, field lists)
6. Features and Implementation have identical `#` and `##` headings
7. Links use the folder, e.g. `[[Features/World]]`, because both folders share file names
8. Every feature has a unique tag, numbered in order and never reused, with one prefix per `#` category
9. Every feature tag appears on at least one requirement in Implementation, and every requirement tag exists in the matching Features file
10. Each fact is written once; other files point to it
11. Features contain no questions; they are in `Open Questions.md`
