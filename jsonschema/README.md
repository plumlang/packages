# jsonschema

Validate `Json` values against a [JSON Schema](https://json-schema.org):
check that a config file, an API request or a document has the shape
you expect, and get every problem with a JSON-pointer path to it. It
reads the structural keywords of drafts 4, 6, 7, 2019-09 and 2020-12,
and passes the official
[JSON Schema Test Suite](https://github.com/json-schema-org/JSON-Schema-Test-Suite)
for them (777 cases for 2020-12, 490 for draft 4).

## Install

```sh
plum add jsonschema
```

## Example

```plum
seed jsonschema

plant schema: Json = {"type": "object", "required": ["name"], "properties": {"name": {"type": "string", "minLength": 1}, "age": {"type": "integer", "minimum": 0}, "tags": {"type": "array", "items": {"type": "string"}, "uniqueItems": good}}, "additionalProperties": bad}

plant ada: Json = {"name": "Ada", "age": 36, "tags": ["math"]}
drop(jsonschema.is_valid(ada, schema))    # good

plant broken: Json = {"age": -1, "tags": ["x", "x"], "nickname": "?"}
for e in jsonschema.validate(broken, schema) {
    drop(e)
}
```

prints

```text
good
(root): the property 'name' is required
/age: -1 is less than the minimum 0
/tags: items 0 and 1 are equal ("x")
/nickname: the property 'nickname' is not allowed
```

A schema usually comes from a file: `json.parse(fs.read("schema.json"))`.

## API

| Name | What it does |
|---|---|
| `validate(instance: Json, schema: Json, strict: bool = bad) -> list[SchemaError]` | every way `instance` fails `schema`; `[]` when it is valid |
| `is_valid(instance: Json, schema: Json, strict: bool = bad) -> bool` | does it match? |
| `check(instance: Json, schema: Json, strict: bool = bad)` | throws a `ValueError` listing every error, or returns |
| `unsupported_keywords(schema: Json) -> list[str]` | the keywords in a schema that `validate` skips |
| `type_name(value: Json) -> str` | "null", "boolean", "integer", "number", "string", "array" or "object" |
| `escape_pointer(token: str) -> str` | a JSON-pointer token with `~` and `/` escaped |
| `KEYWORDS`, `UNSUPPORTED` | the keywords checked, and those known but not checked |

`SchemaError` has `path` (a JSON pointer into the instance, "" for the
whole value), `keyword` ("type", "required", ...), `message`, and
`schema_path` (like `#/properties/age/minimum`); printing it gives
`path: message`.

With `strict: good`, a schema that uses an unsupported or unknown
keyword throws a `ValueError` instead of being partly checked. A
malformed schema, a `$ref` that isn't local or points to nothing, and
references that loop forever also throw a `ValueError`.

### Keywords checked

- Any value: `type` (a name or a list), `enum`, `const`, `allOf`,
  `anyOf`, `oneOf`, `not`, `if` / `then` / `else`, `$ref`, and the
  schemas `true` and `false`.
- Numbers: `minimum`, `maximum`, `exclusiveMinimum`,
  `exclusiveMaximum` (as numbers, or draft 4's bools), `multipleOf`
  (exact on the decimal digits, so 0.3 is a multiple of 0.1).
- Strings: `minLength`, `maxLength`, counted in characters (code
  points), not bytes.
- Arrays: `items` (a schema, or draft 4-7's list with
  `additionalItems`), `prefixItems`, `minItems`, `maxItems`,
  `uniqueItems`, `contains`, `minContains`, `maxContains`.
- Objects: `properties`, `required`, `additionalProperties` (a bool or
  a schema), `minProperties`, `maxProperties`, `propertyNames`,
  `dependentRequired`, `dependentSchemas`, `dependencies`.

`integer` follows the specification: 1.0 is an integer. Equality for
`enum`, `const` and `uniqueItems` is by value, and 1 equals 1.0.

## Limitations

- **No `pattern`, `patternProperties` or `format`.** Plumlang 2.3 has
  no regular expressions, so `pattern` and `patternProperties` are
  skipped (and `additionalProperties` isn't applied to an object whose
  schema has `patternProperties`, since which keys those cover is
  unknown). `format` is an annotation, as 2020-12 makes it by default;
  check formats such as email or dates with the `validate` package.
- **Only local `$ref`s**: `#`, and JSON pointers such as
  `#/$defs/name` or `#/definitions/name`. No remote references, `$id`
  base URIs, `$anchor`, `$dynamicRef` or `$recursiveRef`. Keywords
  beside a `$ref` are applied too (as in 2019-09 and later; draft 7 and
  earlier ignore them).
- No `unevaluatedProperties` / `unevaluatedItems`, content keywords or
  annotation output.
- `anyOf`, `oneOf` and `not` report one error for the whole keyword, not
  the errors of each branch.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
