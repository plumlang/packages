# inflect

English inflection for Plumlang: the plural or singular of a noun, "a"
or "an", ordinals ("21st", "twenty-first"), numbers in words, and
conversions between camelCase, PascalCase, snake_case, kebab-case,
CONSTANT_CASE and Title Case. Handy for messages ("1 file", "3 files"),
code generators and report text.

## Install

```sh
plum add inflect
```

## Example

```plum
seed inflect

drop(inflect.plural("child"))                     # children
drop(inflect.singular("analyses"))                # analysis
drop(inflect.quantity(3, "box"))                  # 3 boxes
drop(inflect.with_article("hour"))                # an hour
drop(inflect.ordinal(22))                         # 22nd
drop(inflect.ordinal_words(22))                   # twenty-second
drop(inflect.number_to_words(1234))               # one thousand two hundred thirty-four
drop(inflect.snake_case("parseHTTPResponse"))     # parse_http_response
drop(inflect.camel_case("user_id"))               # userId
drop(inflect.words("XMLHttpRequest"))             # ["XML", "Http", "Request"]
```

## API

Nouns:

| Name | What it does |
|---|---|
| `plural(word: str) -> str` | the plural; a word that is already plural comes back unchanged |
| `singular(word: str) -> str` | the singular; a word that is already singular comes back unchanged |
| `pluralize(word: str, count: int) -> str` | singular when `count` is 1 or -1, plural otherwise |
| `quantity(count: int, word: str) -> str` | `"3 boxes"`, `"1 box"` |
| `is_uncountable(word: str) -> bool` | the same in both numbers ("sheep", "information")? |
| `article(word: str) -> str` | "a" or "an", by sound: "an hour", "a user", "an FBI agent" |
| `with_article(word: str) -> str` | `"an apple"` |

`plural` and `singular` keep a capital first letter or an all-capitals
word, and in a phrase change only the last word ("ice cream" gives "ice
creams").

Numbers:

| Name | What it does |
|---|---|
| `ordinal(n: int) -> str` | `"1st"`, `"12th"`, `"22nd"` |
| `ordinal_suffix(n: int) -> str` | `"st"`, `"nd"`, `"rd"` or `"th"` |
| `number_to_words(n: int) -> str` | `"forty-two"`, `"minus five"`; every int |
| `ordinal_words(n: int) -> str` | `"first"`, `"twentieth"`, `"one hundredth"` |

Case:

| Name | `"user account ID"` gives |
|---|---|
| `words(text: str) -> list[str]` | `["user", "account", "ID"]` |
| `camel_case(text: str) -> str` | `userAccountId` |
| `pascal_case(text: str) -> str` | `UserAccountId` |
| `snake_case(text: str) -> str` | `user_account_id` |
| `kebab_case(text: str) -> str` | `user-account-id` |
| `constant_case(text: str) -> str` | `USER_ACCOUNT_ID` |
| `title_case(text: str) -> str` | `User Account Id` |
| `sentence_case(text: str) -> str` | `User account id` |
| `capitalize(text: str) -> str` | the first character a capital, the rest small |

`words` splits at spaces, punctuation, `_` and `-`, and where case
changes: `parseHTTPResponse2` is `parse`, `HTTP`, `Response2` (digits stay
with the word before them).

## Limitations

- Plurals come from suffix rules and a table of about 150 irregular and
  uncountable nouns. Unusual words can still come out wrong (a word
  ending in `-man` is taken to become `-men`, except the few in the
  table such as "human"), and a word ending in `-ses` may be read as
  `-se` when it is `-sis` or `-s`. Words whose plural depends on meaning
  ("die", "index", "medium") get one answer.
- `article` goes by spelling with a list of exceptions; it can't know
  every pronunciation (it says "a x" and "an MP3", but "a history").
- Numbers in words use short scales and American style, without "and"
  ("one hundred one").
- Case conversions treat only ASCII letters as having case: other
  letters stay in their words but are never capitalized or split on.
  Acronyms become ordinary words (`HTTPServer` gives `httpServer`).

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
