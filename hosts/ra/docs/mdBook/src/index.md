# Markdown Features

A quick showcase of common Markdown features.

## Headings

# H1
## H2
### H3
#### H4
##### H5
###### H6

## Text formatting

- **Bold**
- *Italic*
- ***Bold and italic***
- ~~Strikethrough~~
- `Inline code`
- A normal paragraph with a line break.  
  Second line (two trailing spaces).

> Blockquote
>
> > Nested blockquote

## Lists

### Unordered

- Item A
- Item B
  - Nested item
  - Another nested item
- Item C

### Ordered

1. First
2. Second
   1. Nested
   2. Nested
3. Third

### Task list

- [x] Done
- [ ] Todo
- [ ] Another todo

## Links and images

- [Example link](https://example.com)
- <https://example.com>
- Reference link: [mdBook][mdbook]

[mdbook]: https://rust-lang.github.io/mdBook/

Image:

![Placeholder image](https://via.placeholder.com/300x120.png?text=Markdown+Image)

## Code

Inline: `nix build .#something`

Fenced block:

```nix
{ lib, ... }:
{
  services.mdbook = {
    enable = true;
    src = ./docs/mdBook;
  };
}
```

```sh
cd hosts/ra/docs/mdBook
mdbook serve
```

## Table

| Feature | Syntax | Example |
| --- | --- | --- |
| Bold | `**text**` | **text** |
| Italic | `*text*` | *text* |
| Code | `` `code` `` | `code` |

## Horizontal rule

---

## Footnote

Here is a footnote reference.[^1]

[^1]: This is the footnote content.

## HTML (inline)

<details>
  <summary>Expandable section</summary>

  Content inside an HTML details block.

</details>

## Escaping

Use backslashes to show literal characters: \*not italic\*, \`not code\`.
