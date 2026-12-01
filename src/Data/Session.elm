module Data.Session exposing
    ( Session
    , User
    , addToCart
    , cartCount
    , clearCart
    , decode
    , encode
    , favoriteIds
    , isFavorite
    , login
    , logout
    , removeFromCart
    , setQuantity
    , toggleFavorite
    )

import Dict exposing (Dict)
import Json.Decode as Decode exposing (Decoder)
import Json.Encode as Encode
import Set exposing (Set)

type alias User =
    { name : String
    , email : String
    }

type alias Session =
    { favorites : Set Int
    , cart : Dict Int Int
    , user : Maybe User
    }

empty : Session
empty =
    { favorites = Set.empty
    , cart = Dict.empty
    , user = Nothing
    }

favoriteIds : Session -> List Int
favoriteIds session =
    Set.toList session.favorites

isFavorite : Int -> Session -> Bool
isFavorite id session =
    Set.member id session.favorites

toggleFavorite : Int -> Session -> Session
toggleFavorite id session =
    if Set.member id session.favorites then
        { session | favorites = Set.remove id session.favorites }

    else
        { session | favorites = Set.insert id session.favorites }

addToCart : Int -> Session -> Session
addToCart id session =
    setQuantity id (Dict.get id session.cart |> Maybe.withDefault 0 |> (+) 1) session

setQuantity : Int -> Int -> Session -> Session
setQuantity id quantity session =
    if quantity <= 0 then
        removeFromCart id session

    else
        { session | cart = Dict.insert id (min 99 quantity) session.cart }

removeFromCart : Int -> Session -> Session
removeFromCart id session =
    { session | cart = Dict.remove id session.cart }

clearCart : Session -> Session
clearCart session =
    { session | cart = Dict.empty }

cartCount : Session -> Int
cartCount session =
    Dict.foldl (\_ quantity total -> total + quantity) 0 session.cart

login : User -> Session -> Session
login user session =
    { session | user = Just user }

logout : Session -> Session
logout session =
    { session | user = Nothing }

encode : Session -> Encode.Value
encode session =
    Encode.object
        [ ( "favorites", Encode.list Encode.int (Set.toList session.favorites) )
        , ( "cart", Encode.list encodeLine (Dict.toList session.cart) )
        , ( "user", Maybe.map encodeUser session.user |> Maybe.withDefault Encode.null )
        ]

encodeLine : ( Int, Int ) -> Encode.Value
encodeLine ( id, quantity ) =
    Encode.object
        [ ( "id", Encode.int id )
        , ( "qty", Encode.int quantity )
        ]

encodeUser : User -> Encode.Value
encodeUser user =
    Encode.object
        [ ( "name", Encode.string user.name )
        , ( "email", Encode.string user.email )
        ]

decode : Decode.Value -> Session
decode value =
    Decode.decodeValue decoder value
        |> Result.withDefault empty

decoder : Decoder Session
decoder =
    Decode.map3 Session
        (optional "favorites" (Decode.list Decode.int |> Decode.map Set.fromList) Set.empty)
        (optional "cart" (Decode.list lineDecoder |> Decode.map Dict.fromList) Dict.empty)
        (optional "user" (Decode.nullable userDecoder) Nothing)

optional : String -> Decoder a -> a -> Decoder a
optional name valueDecoder fallback =
    Decode.oneOf
        [ Decode.field name valueDecoder
        , Decode.succeed fallback
        ]

lineDecoder : Decoder ( Int, Int )
lineDecoder =
    Decode.map2 Tuple.pair
        (Decode.field "id" Decode.int)
        (Decode.field "qty" Decode.int)

userDecoder : Decoder User
userDecoder =
    Decode.map2 User
        (Decode.field "name" Decode.string)
        (Decode.field "email" Decode.string)
