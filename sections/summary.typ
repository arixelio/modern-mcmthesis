*Question.* Two bike stations open with six bikes each. During the morning
rush, nine riders want to leave from East and three from West. A truck can
move up to four bikes from West to East in one trip. How many should it carry?

*Method.* We compare all five possible loads using simulated demand. We assume
that no bike returns before the rush ends. Under this assumption, the number of
successful pickups at each station is the smaller of its available stock and
the number of riders waiting there.

*Results.* Moving three bikes raises the number of successful pickups from
9 to 12. A fourth bike would sit unused at East while one rider at West
would go without. The recommendation depends on demand. If one rider switches
from East to West, a load of two bikes serves everyone.

*Using this example.* Compile `main.typ` to see how the template presents
the model, the data and the results. Each chapter pairs Typst source with
its typeset output. To start your own paper, edit the team number and title
in `config.typ` and replace the text in `sections/summary.typ`. The template
adds the summary heading and keywords.
