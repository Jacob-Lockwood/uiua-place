# Experimental!
Http ~ "gh: ekgame/uiua-uwu uwu-http"
HttpServer ~ "gh: ekgame/uiua-uwu uwu-http-server"
~ "gh: ekgame/uiua-uwu uwu-html" ~ Html
~ "./util.ua" ~ D! HandleConnection! HandledResponse PatchElements ReqIP SSE! SendSSEHeader Serve! Text!

Icon ← Html.Span!°⊸Class"material-symbols-outlined"

HandleIndex ← Http.ResponseOk Html!(ToString Html {
  Head {
    Scr ← Html.Script!(°⊸Type"module"°⊸Src)⊙""
    Title "uiua.place"
    Meta!(°⊸Charset "UTF-8")
    Meta!(°⊸Name "viewport" °⊸Content "width=device-width, initial-scale=1.0")
    Link!(°⊸Rel"stylesheet" °⊸Href"https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0")
    Scr "https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"
    Scr "https://cdn.jsdelivr.net/gh/starfederation/datastar@1.0.0-RC.8/bundles/datastar.js"
  }
  Body!°⊸Class"bg-blue-950 text-pink-50 font-[Uiua386]" {
    HIcon ← Div!(°⊸Class"hidden group-hover:block") Icon
    Div!(°⊸Class"flex mx-auto mt-40 max-w-[80vw]") {
      Button!(
        °⊸Class"block text-6xl h-min aspect-square rounded-full pl-4 pr-3 -mt-1 mr-8 bg-blue-800"
      ) "▷"
      ⍚Div!(°⊸Class"flex flex-col group") ⍉⊃[
      | ⍚(Pre!(°⊸Class"text-6xl font-[inherit] border-blue-800") ¤)
      | ⍚⋅(HIcon "edit")
      | ⍚⋅(HIcon "delete")
      ] $ &p"Hello, world!"
    }
    Div!(°⊸Class"m-20") {
      Button!(°⊸Id"btn" D!On!Click "@get('/update')" °⊸Class"cursor-pointer") "click me to post update"
      Div!(°⊸Id"foo" D!Init "@get('/updates')") "waiting for updates..."
    }

    Text!P!(
      °⊸Id"a" D!Signals!C 5 D!OnInterval"$c && $c--"
    ) "$c ? `wait ${$c} seconds to edit` : `you may now edit`"

    P!(°⊸Class"mx-auto max-w-[70vw]") $"your IP is: _" ReqIP
  }
})

┌─╴DataManager
  |NewThread {Id}
  |NewSubscriber {Handle}
  |TextUpdate {Text}
  # ? Text Handle
  DispatchUpdate ↚ PatchElements Html!Div!°⊸Id"foo"
  ~ {Threads Subscribers}
  Thread ← spawn(
    &p"datamanager thread spawned"
    New [0] []
    ⍢(⍣(Select! ← ≡◇∘ ▽≡⍡(1⍩⍚°^|0)
        ⍜⌟Threads(
          ⊸≡⍣(1 □tryrecv|0 ⋅□)                 # IsOk Messages Threads ?
          ⊃(▽|▽¬⨬(/↥◇⌕"Invalid thread id"|⋅0)) # Messages Threads ?
          ⟜(⊂Select!NewThread)
        )
        ⍜⊙Subscribers(
          ⟜(⊂Select!NewSubscriber)
          Select!TextUpdate
          ⍣(▽≡⌞⍣(1⊸DispatchUpdate|0) ⊢|∘)
        )
      | ⍤0?&p"ThreadError")
    | 1)
  )
  Send ← send Thread
  # ? StreamHandle
  Subscribe ← ⊃(Send NewSubscriber|SendSSEHeader)
└─╴

# HandleUpdates ← HandledResponse SSE!Html!(
#   ◌⍥₁₀⊃(+₁|&sl0.5 PatchElements Div!°⊸Id"foo") 1
# )
HandleUpdates ← HandledResponse DataManager.Subscribe Http.Request.StreamHandle

"0.0.0.0:8000"
⍢(DataManager!(Send NewThread) poolHandleConnection!Http.Request!⍡(
    HandleIndex ⍩°"/"⊸Path
  | HandleUpdates ⍩°"/updates"⊸Path
  | ⍩°"/update"⊸Path
    ⍣(DataManager!(Send TextUpdate) $"_" now|&p$"failed to post update: _")
    HandledResponse SSE!Html!(PatchElements Button!(°⊸Id"btn") "waiting")
  | HttpServer.Errors.RespondPageNotFound
  ) &tcpa
| 1
) &tcpl
