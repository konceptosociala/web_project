module Route exposing (Route(..), crumbs, fromUrl, href)

import Data.Category as Category
import Url exposing (Url)
import Url.Parser as Parser exposing ((</>), (<?>), Parser, int, map, oneOf, s, top)
import Url.Parser.Query as Query

type Route
    = Home
    | About
    | Catalog (Maybe String)
    | Product Int
    | Gallery
    | Favorites
    | Cart
    | Contacts
    | NotFound

parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Home top
        , map About (s "about")
        , map Catalog (s "catalog" <?> Query.string "category")
        , map Product (s "product" </> int)
        , map Gallery (s "gallery")
        , map Favorites (s "favorites")
        , map Cart (s "cart")
        , map Contacts (s "contacts")
        ]

fromUrl : Url -> Route
fromUrl url =
    let
        ( path, query ) =
            case String.split "?" (Maybe.withDefault "" url.fragment) of
                [] ->
                    ( "", Nothing )

                [ only ] ->
                    ( only, Nothing )

                first :: rest ->
                    ( first, Just (String.join "?" rest) )
    in
    { url | path = path, query = query, fragment = Nothing }
        |> Parser.parse parser
        |> Maybe.withDefault NotFound

href : Route -> String
href route =
    case route of
        Home ->
            "#/"

        About ->
            "#/about"

        Catalog Nothing ->
            "#/catalog"

        Catalog (Just category) ->
            "#/catalog?category=" ++ Url.percentEncode category

        Product id ->
            "#/product/" ++ String.fromInt id

        Gallery ->
            "#/gallery"

        Favorites ->
            "#/favorites"

        Cart ->
            "#/cart"

        Contacts ->
            "#/contacts"

        NotFound ->
            "#/"

crumbs : (Int -> Maybe String) -> Route -> List ( String, Route )
crumbs productName route =
    ( "Головна", Home )
        :: (case route of
                Home ->
                    []

                About ->
                    [ ( "Про крамницю", About ) ]

                Catalog Nothing ->
                    [ ( "Каталог", Catalog Nothing ) ]

                Catalog (Just category) ->
                    [ ( "Каталог", Catalog Nothing ), ( Category.label category, route ) ]

                Product id ->
                    [ ( "Каталог", Catalog Nothing )
                    , ( productName id |> Maybe.withDefault "Товар", route )
                    ]

                Gallery ->
                    [ ( "Галерея", Gallery ) ]

                Favorites ->
                    [ ( "Обране", Favorites ) ]

                Cart ->
                    [ ( "Кошик", Cart ) ]

                Contacts ->
                    [ ( "Контакти", Contacts ) ]

                NotFound ->
                    [ ( "Сторінку не знайдено", NotFound ) ]
           )
