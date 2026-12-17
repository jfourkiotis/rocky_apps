1. create a github repo for this project
2. compile a figcraft release for rocky 9.*
3. setup a typst document that uses the most important 3rd party modules, like: 
Commonly used packages by need

Diagrams and drawing: cetz (a general drawing library, the TikZ equivalent), fletcher (arrow/node diagrams like flowcharts and commutative diagrams, built on CetZ), chronos (sequence diagrams).
Plots and charts: lilaq (data plotting), cetz-plot (plots inside CetZ).
Code: codly (nicer code blocks with line numbers, language badges, highlighting of specific lines).
Math and science: physica (physics notation shortcuts), unify (SI units and numbers), mitex (lets you paste LaTeX math as is), quill (quantum circuits).
Presentations: touying (full-featured slides), polylux (simpler).
Callout boxes: showybox, gentle-clues (note/warning/tip boxes).
Documents: glossarium (glossaries/acronyms), hydra (running headers showing the current section), i-figured (per-chapter figure numbering), wrap-it (text wrapping around figures).

and create a typst tarball with the typst musl plus the above (and whatever else you propose). 
4. For the above, create a github release 
