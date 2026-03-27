# uiua-place

develop:

```
ENV=dev nodemon --exec "uiua run --no-format" main.ua
```

remember r/place? so this will be like that, but instead of a picture we're making a uiua program!

working with a single line

data to be stored:

- the actual text
- a mapping of IP addresses to timestamp of last edit

send the actual text via server-side-events every time it's edited.
