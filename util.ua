# Experimental!
HttpServer ~ "gh: ekgame/uiua-uwu uwu-http-server"
Http ~ "gh: ekgame/uiua-uwu uwu-http" ~ Request
HotReload ~ "../uiua-modules/ekgame/uiua-uwu/uwu-http-server/hot-reload.ua"
Assert ~ "gh: ekgame/uiua-uwu uwu-assert"
~ "gh: ekgame/uiua-uwu uwu-html" ~ Html
~ "gh: ekgame/uiua-uwu uwu-xml" ~ Element

# ? Stream
SendSSEHeader ← Http!(
  &w"\r\n\r\n"⊸&w RawResponseHeader!(Dump New) 200 Headers!(
    Default
    Add "X-Accel-Buffering" "no"
    Add "Cache-Control" "no-cache"
    Add "Content-Type" "text/event-stream"
    Add "Connection" "keep-alive"
  )
)
# send SSE messages within the function body. calls ^ with `Request.StreamHandle`
SSE! ← ⊃(&cl|^|SendSSEHeader) Request.StreamHandle

# mark a connection as already handled
HandledResponse ← map{"Tag"}{"HandledResponse"}

HandleConnection! ← HttpServer!⍣(
  ⊸Assert!StreamHandle
  ⊸Http.ParseRequestFromStream

  ⍣(HotReload.BuildVersionEndpoint
  | ^
  | ⍩˜Errors.RespondInternalServerError ?&p"ERROR"
  )

  ⍡(Errors.RespondInternalServerError "Request was not handled" ⊸⍩Assert!Struct!Request|∘)
  ⍡(◌⍩°HandledResponse
  | ⊸⍩Assert!Struct!Http.Response
    HotReload.InsertScript
    &cl ⊸&w Http!(RawResponse.ToBytes Response.ToRawResponse)
  )
| &p $"Error: _" &cl)
# put routing logic here. `Serve!(Response ? Request)`
Serve! ← ⍢(◌poolHandleConnection!^ &tcpa|1) &tcpl

# ? Element Stream
PatchElements ← (
  ⍜°/$"_\n_"⍚$"data: elements _" Html.ToString
  &w $"event: datastar-patch-elements\n_\n\n"
)
# ? SignalsMap Stream
PatchSignals = (
  &w $"event: datastar-patch-signals\ndata: signals _\n\n" json
)
# make a data-attribute setter.
# `CamelCase` → `kebab-case`; `Prop!Mod` → `prop:mod`
D! ←^ (
  ¯⌵/$"_-_"⊜□\+=1⊸± ⍜⊜∘≡(⊂@:¯↘1)⊸⦷"!\W" °□₁
  $$ ⍜⊙Raw⊂ ⊂" data-_=" repr$"\_"
)
# Element ? Name:String Val:String Element
AddAttr ← ⍜(⊙⊙Element.Tag.Attrs|insert∩□)
# make an element's text be computed
Text! ← AddAttr "data-text" ⊙(^ "")
# IP ? Request
ReqIP ← ↙⊸˜⨂@:&tcpaddr Request.StreamHandle
# Map ? Request
Signals = unjson Http.QueryValues.GetOne"datastar" Request.Query
