# SpinSanitize

Make HTML that users wrote safe to show, on CRuby and native [Spinel](https://github.com/rubyspins/spinel) binaries.

```ruby
# Gemfile: gem "spin-sanitize"
require "spin_sanitize"

SpinSanitize.sanitize('<p onclick="x()">Hi <script>alert(1)</script><a href="javascript:x()">you</a></p>')
# => "<p>Hi <a>you</a></p>"
```

It allows the tags and attributes that Rails' `sanitize` does. For your own lists, keep a policy in a constant:

```ruby
CHAT = SpinSanitize::Policy.new(
  tags: %w[p br b i a mention],
  attributes: %w[title],
  only: {"a" => %w[href], "mention" => %w[sgid]}, # these tags get these attributes instead
  rel: "nofollow noopener noreferrer"             # set on every link
)

CHAT.sanitize(html)
CHAT.clean(Nokogiri::HTML5.fragment(html)) # cleans the tree in place, to go on working with it
```

## What it does

- A tag that isn't allowed goes and its text stays. `script`, `style`, `iframe`, `svg` and others in `Policy::DROP` go with everything in them. So do comments.
- Links stay when they start with `http://`, `https://`, `mailto:`, `/` or `#`. Others, like `page.html`, lose the address.
- A policy can't allow what this gem doesn't check, such as `script`, `style` or `onclick`: `Policy.new` raises `ArgumentError`.
- HTML nested more than 400 deep raises `ArgumentError`. Clean text when it is saved, or rescue that, so one text can't break a page.

Show the result in a page's body as it is. Changing it afterwards, or putting it inside an attribute or a `<script>`, can make it unsafe again.

## Verify

```sh
bundle install
SPINEL_ROOT=/path/to/spinel bin/verify # same results on CRuby and native
```

## License

MIT
