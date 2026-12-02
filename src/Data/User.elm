module Data.User exposing (User, decoder)

import Json.Decode as Decode exposing (Decoder)


type alias User =
    { uid : String
    , name : String
    , email : Maybe String
    , photo : Maybe String
    }


decoder : Decoder User
decoder =
    Decode.map4 User
        (Decode.field "uid" Decode.string)
        (Decode.oneOf
            [ Decode.field "name" Decode.string
            , Decode.succeed "Користувач"
            ]
        )
        (Decode.maybe (Decode.field "email" Decode.string))
        (Decode.maybe (Decode.field "photo" Decode.string))
