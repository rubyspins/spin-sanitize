# Changelog

## 0.1.0

First release.

- `SpinSanitize.sanitize` keeps the tags and attributes Rails allows.
- `SpinSanitize::Policy` takes your own lists, per-tag attributes and a `rel` for links, and cleans a string or a Nokogiri fragment.
