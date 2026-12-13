# mustache

[Mustache](https://mustache.github.io/) templates for Plumlang:
logic-less templates for HTML, e-mail, config files or any text. It
passes every case of the official
[Mustache specification](https://github.com/mustache/spec)'s required
modules (interpolation, sections, inverted sections, comments, partials
and set delimiters): 136 cases, all in its tests.

## Install

```sh
plum add mustache
```

## Example

```plum
seed mustache

plant page = """
    <h1>\{\{title\}\}</h1>
    \{\{#items\}\}
      \{\{>item\}\}
    \{\{/items\}\}
    \{\{^items\}\}
      <p>Nothing yet.</p>
    \{\{/items\}\}
    """
plant partials: map[str, str] = {"item": "<li>\{\{name\}\}: \{\{price\}\}</li>\n"}
plant data: Json = {"title": "Plums & pears", "items": [{"name": "Plum", "price": 3}, {"name": "Pear", "price": 2}]}
drop(mustache.render(page, data, partials))
```

```text
<h1>Plums &amp; pears</h1>
  <li>Plum: 3</li>
  <li>Pear: 2</li>
```

In a Plumlang string literal every `{` and `}` is written `\{` and `\}`,
since braces start interpolation; templates usually come from files
instead: `mustache.render(fs.read("page.mustache"), data)`.

To render one template many times, parse it once:

```plum
plant row = mustache.compile("\{\{name\}\} (\{\{age\}\})")
plant people: list[Json] = [{"name": "Ada", "age": 36}, {"name": "Alan", "age": 41}]
for person in people {
    drop(row.render(person))                  # Ada (36), then Alan (41)
}
```

## Templates

| Tag | Meaning |
|---|---|
| `{{name}}` | the value, HTML-escaped (`& < > " '`) |
| `{{{name}}}`, `{{& name}}` | the value as it is |
| `{{a.b.c}}` | a dotted name: `a` is looked up through the context stack, then `b` and `c` inside it |
| `{{.}}` | the current item (in a section over a list) |
| `{{#name}}...{{/name}}` | a section: once per item of a list, once with a map or other true value pushed as the context, never for a false one |
| `{{^name}}...{{/name}}` | an inverted section: once if the value is false or missing |
| `{{! comment }}` | nothing |
| `{{> name}}` | the partial `name`, rendered with the current context; a partial on a line of its own is indented like the tag |
| `{{=<% %>=}}` | from here on, tags are written `<%name%>` |

A tag alone on its line (sections, inverted sections, comments, partials,
delimiter changes) takes its whole line with it, so templates can be laid
out readably. False values: `none`, `bad`, `""` and `[]`; `0` and `{}`
are true. Values are written as: strings as they are, whole numbers
without a point (`2.0` as `2`), bools as `true` / `false`, `none` as
nothing, lists and maps as JSON.

## API

| Name | What it does |
|---|---|
| `render(template: str, data: Json, partials: map[str, str] = {:}) -> str` | parse and render |
| `compile(template: str) -> Template` | parse once; `TemplateError` for an unclosed tag or section, a mismatched close or a bad delimiter tag |
| `Template.render(data: Json, partials: map[str, str] = {:}) -> str` | render a parsed template |
| `escape_html(text: str) -> str` | `&`, `<`, `>`, `"` and `'` as entities |
| `is_falsey(value: Json) -> bool` | does a section skip this value? |
| `to_text(value: Json) -> str` | how a tag writes a value |
| `TemplateError` | a `ValueError` with the template `line` |

A missing name renders as nothing, and a missing partial as nothing, as
the specification says. A partial that includes itself works as long as
the data ends the recursion; past 100 levels it is a `TemplateError`.

## Limitations

- No lambdas (the spec's optional `~lambdas` module): Plumlang's `Json`
  values hold data, not functions. Compute values before rendering.
- No template inheritance (the optional `~inheritance` module, `{{<parent}}`
  and `{{$block}}`) and no dynamic partial names (`{{>*name}}`).
- Data is `Json`. Tree objects can be put in a `Json` value and are seen
  as maps of their fields; their methods are not called.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
