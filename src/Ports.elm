port module Ports exposing (authChanged, authFailed, saveSession, signIn, signOut)

import Json.Decode as Decode
import Json.Encode as Encode


port saveSession : Encode.Value -> Cmd msg


port signIn : String -> Cmd msg


port signOut : () -> Cmd msg


port authChanged : (Decode.Value -> msg) -> Sub msg


port authFailed : (String -> msg) -> Sub msg
