# Experimental!
Http ~ "gh: ekgame/uiua-uwu uwu-http"
HttpServer ~ "gh: ekgame/uiua-uwu uwu-http-server"
~ "gh: ekgame/uiua-uwu uwu-html" ~ Html
~ "./util.ua" ~ D! HandleConnection! HandledResponse PatchElements PatchSignals ReqIP SSE! SendSSEHeader Serve! Signals Text!

Icon ← Html.Span!°⊸Class"material-symbols-outlined"

HandleIndex ← Http.ResponseOk Html!(ToString Html⋅{
  Head {
    Scr ← Html.Script!(°⊸Type"module"°⊸Src)⊙""
    Title "uiua.place"
    Meta!(°⊸Charset "UTF-8")
    Meta!(°⊸Name "viewport" °⊸Content "width=device-width, initial-scale=1.0")
    Link!(°⊸Rel"stylesheet" °⊸Href"https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0")
    Scr "https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"
    Scr "https://cdn.jsdelivr.net/gh/starfederation/datastar@1.0.0-RC.8/bundles/datastar.js"
    Style "@font-face{font-family:Uiua386;src:url(Uiua386.ttf)}"
  }
  Body!°⊸Class"bg-blue-950 text-pink-50 font-[Uiua386]" {
    # HIcon ← Div!(°⊸Class"hidden group-hover:block") Icon
    # Div!(°⊸Class"flex mx-auto mt-40 max-w-[80vw]") {
    #   Button!(
    #     °⊸Class"block text-6xl h-min aspect-square rounded-full pl-4 pr-3 -mt-1 mr-8 bg-blue-800"
    #   ) "▷"
    #   ⍚Div!(°⊸Class"flex flex-col group") ⍉⊃[
    #   | ⍚(Pre!(°⊸Class"text-6xl font-[inherit] border-blue-800") ¤)
    #   | ⍚⋅(HIcon "edit")
    #   | ⍚⋅(HIcon "delete")
    #   ] $ &p"Hello, world!"
    # }
    Div!(°⊸Class"mt-20 text-center text-4xl") {
      Text!Button!(
        °⊸Id"btn"
        °⊸Class"cursor-pointer"
        D!Signals!C 5
        D!OnInterval"$c && $c--"
        D!On!Click "@get('/update')"
        D!Attr!Disabled "$c > 0"
      ) "$c ? `wait ${$c} seconds` : `click to post update`"
      Div!(°⊸Id"foo" D!Init "@get('/updates')") recv 0
    }
    # P!(°⊸Class"mx-auto max-w-[70vw]") $"your IP is: _" ReqIP
  }
})

# ? Text Handle
DispatchUpdate ↚ PatchElements Html!Div!°⊸Id"foo"

Send ← send 0

|NewSubscriber {Handle}
|TextUpdate {Text}

Subscribe     ← ⊃(Send NewSubscriber|SendSSEHeader)
HandleUpdates ← HandledResponse Subscribe Http.Request.StreamHandle

HandleUpdate ← HandledResponse (
  ⍣(Send TextUpdate $"_" now|&p$"failed to post update: _")
  SSE!˜PatchSignals⟜(insert"c"9 Signals)
)

AcceptConnection ← HandleConnection!Http.Request!⍡(
  HandleIndex ⍩°"/"⊸Path
| HandleUpdates ⍩°"/updates"⊸Path
| HandleUpdate ⍩°"/update"⊸Path
| ⍩HttpServer.ServeStatic $"_/_" ThisFileDir "/public"
| HttpServer.Errors.RespondPageNotFound
) &tcpa

~ {Threads Subscribers Text}
&tcpl "0.0.0.0:8000"
New [] [] "Hello!"
&p"starting server"
⍢(Select! ← ≡◇°^ ▽≡⍣(1⍚⍜°^∘|0)
  ⊃(˜sendText|⍜Threads⊂)⊙(poolAcceptConnection)
  ⍜⌟Threads(
    ⊸≡⍣(1 □tryrecv|0 ⋅□)                 # IsOk Messages Threads ?
    ⊃(▽|▽¬⨬(/↥◇⌕"Invalid thread id"|⋅0)) # Messages Threads ?
  )
  ⟜⍜⊙Subscribers(
    ⟜(⊂Select!NewSubscriber)
    ⍣(▽⊸≡⌞⍣(1DispatchUpdate|0) ⊢|⋅∘) Select!TextUpdate
  )
  ⍜⊙Text⍣(◇⊙◌⊢|⋅∘) Select!TextUpdate
| 1)
