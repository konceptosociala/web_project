module Data.Order exposing
    ( Contact
    , Delivery(..)
    , Line
    , Order
    , decoder
    , deliveries
    , deliveryFromString
    , deliveryLabel
    , deliveryToString
    , encode
    , itemCount
    , total
    )

import Json.Decode as Decode exposing (Decoder)
import Json.Encode as Encode
import Time


type Delivery
    = Pickup
    | NovaPoshta
    | Courier


type alias Contact =
    { name : String
    , phone : String
    , email : String
    , delivery : Delivery
    , address : String
    , comment : String
    }


type alias Line =
    { productId : Int
    , name : String
    , price : Int
    , quantity : Int
    }


type alias Order =
    { id : String
    , createdAt : Time.Posix
    , lines : List Line
    , contact : Contact
    }


total : Order -> Int
total order =
    List.foldl (\line sum -> sum + line.price * line.quantity) 0 order.lines


itemCount : Order -> Int
itemCount order =
    List.foldl (\line sum -> sum + line.quantity) 0 order.lines


deliveries : List Delivery
deliveries =
    [ NovaPoshta, Courier, Pickup ]


deliveryLabel : Delivery -> String
deliveryLabel delivery =
    case delivery of
        Pickup ->
            "Самовивіз з крамниці"

        NovaPoshta ->
            "Нова пошта"

        Courier ->
            "Кур'єр"


deliveryToString : Delivery -> String
deliveryToString delivery =
    case delivery of
        Pickup ->
            "pickup"

        NovaPoshta ->
            "nova-poshta"

        Courier ->
            "courier"


deliveryFromString : String -> Maybe Delivery
deliveryFromString value =
    deliveries
        |> List.filter (\delivery -> deliveryToString delivery == value)
        |> List.head


encode : Order -> Encode.Value
encode order =
    Encode.object
        [ ( "id", Encode.string order.id )
        , ( "createdAt", Encode.int (Time.posixToMillis order.createdAt) )
        , ( "lines", Encode.list encodeLine order.lines )
        , ( "contact", encodeContact order.contact )
        ]


encodeLine : Line -> Encode.Value
encodeLine line =
    Encode.object
        [ ( "productId", Encode.int line.productId )
        , ( "name", Encode.string line.name )
        , ( "price", Encode.int line.price )
        , ( "quantity", Encode.int line.quantity )
        ]


encodeContact : Contact -> Encode.Value
encodeContact contact =
    Encode.object
        [ ( "name", Encode.string contact.name )
        , ( "phone", Encode.string contact.phone )
        , ( "email", Encode.string contact.email )
        , ( "delivery", Encode.string (deliveryToString contact.delivery) )
        , ( "address", Encode.string contact.address )
        , ( "comment", Encode.string contact.comment )
        ]


decoder : Decoder Order
decoder =
    Decode.map4 Order
        (Decode.field "id" Decode.string)
        (Decode.field "createdAt" (Decode.map Time.millisToPosix Decode.int))
        (Decode.field "lines" (Decode.list lineDecoder))
        (Decode.field "contact" contactDecoder)


lineDecoder : Decoder Line
lineDecoder =
    Decode.map4 Line
        (Decode.field "productId" Decode.int)
        (Decode.field "name" Decode.string)
        (Decode.field "price" Decode.int)
        (Decode.field "quantity" Decode.int)


contactDecoder : Decoder Contact
contactDecoder =
    Decode.map6 Contact
        (Decode.field "name" Decode.string)
        (Decode.field "phone" Decode.string)
        (Decode.field "email" Decode.string)
        (Decode.field "delivery" Decode.string
            |> Decode.andThen
                (\value ->
                    case deliveryFromString value of
                        Just delivery ->
                            Decode.succeed delivery

                        Nothing ->
                            Decode.fail ("Невідомий спосіб доставки: " ++ value)
                )
        )
        (Decode.field "address" Decode.string)
        (Decode.field "comment" Decode.string)
