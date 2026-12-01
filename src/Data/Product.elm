module Data.Product exposing (Product, listDecoder)

import Json.Decode as Decode exposing (Decoder)

type alias Product =
    { id : Int
    , name : String
    , category : String
    , price : Int
    , rating : Float
    , description : String
    , images : List String
    }

decoder : Decoder Product
decoder =
    Decode.map7 Product
        (Decode.field "id" Decode.int)
        (Decode.field "name" Decode.string)
        (Decode.field "category" Decode.string)
        (Decode.field "price" Decode.int)
        (Decode.field "rating" Decode.float)
        (Decode.field "description" Decode.string)
        (Decode.field "images" (Decode.list Decode.string))

listDecoder : Decoder (List Product)
listDecoder =
    Decode.list decoder
