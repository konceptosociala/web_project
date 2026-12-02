module Data.Product exposing (Product, cover, listDecoder, placeholderImage)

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


placeholderImage : String
placeholderImage =
    "images/placeholder.svg"


cover : Product -> String
cover product =
    List.head product.images
        |> Maybe.withDefault placeholderImage


decoder : Decoder Product
decoder =
    Decode.map7 Product
        (Decode.field "id" Decode.int)
        (Decode.field "name" Decode.string)
        (Decode.field "category" Decode.string)
        (Decode.field "price" Decode.int)
        (Decode.field "rating" Decode.float)
        (Decode.field "description" Decode.string)
        (Decode.oneOf
            [ Decode.field "images" (Decode.list Decode.string)
            , Decode.succeed []
            ]
        )


listDecoder : Decoder (List Product)
listDecoder =
    Decode.list decoder
