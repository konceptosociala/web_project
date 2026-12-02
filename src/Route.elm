module Route exposing (CatalogQuery, Route(..), catalog, crumbs, fromUrl, href, isActive)

import Data.Category as Category
import Url exposing (Url)
import Url.Builder as Builder
import Url.Parser as Parser exposing ((</>), (<?>), Parser, int, map, oneOf, s, top)
import Url.Parser.Query as Query


type Route
    = Home
    | About
    | Catalog CatalogQuery
    | Product Int
    | Gallery
    | Favorites
    | Cart
    | Checkout
    | Orders
    | Contacts
    | NotFound


type alias CatalogQuery =
    { category : Maybe String
    , page : Int
    }


catalog : Maybe String -> Route
catalog category =
    Catalog { category = category, page = 1 }


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Home top
        , map About (s "about")
        , map (\category page -> Catalog { category = category, page = page })
            (s "catalog" <?> Query.string "category" <?> pageQuery)
        , map Product (s "product" </> int)
        , map Gallery (s "gallery")
        , map Favorites (s "favorites")
        , map Cart (s "cart")
        , map Checkout (s "checkout")
        , map Orders (s "orders")
        , map Contacts (s "contacts")
        ]


pageQuery : Query.Parser Int
pageQuery =
    Query.int "page"
        |> Query.map (Maybe.map (max 1) >> Maybe.withDefault 1)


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

        Catalog query ->
            "#/catalog"
                ++ Builder.toQuery
                    (List.filterMap identity
                        [ Maybe.map (Builder.string "category") query.category
                        , if query.page > 1 then
                            Just (Builder.int "page" query.page)

                          else
                            Nothing
                        ]
                    )

        Product id ->
            "#/product/" ++ String.fromInt id

        Gallery ->
            "#/gallery"

        Favorites ->
            "#/favorites"

        Cart ->
            "#/cart"

        Checkout ->
            "#/checkout"

        Orders ->
            "#/orders"

        Contacts ->
            "#/contacts"

        NotFound ->
            "#/"


isActive : Route -> Route -> Bool
isActive current target =
    case ( current, target ) of
        ( Catalog a, Catalog b ) ->
            a.category == b.category

        _ ->
            current == target


crumbs : (Int -> Maybe String) -> Route -> List ( String, Route )
crumbs productName route =
    ( "Головна", Home )
        :: (case route of
                Home ->
                    []

                About ->
                    [ ( "Про крамницю", About ) ]

                Catalog { category } ->
                    case category of
                        Nothing ->
                            [ ( "Каталог", catalog Nothing ) ]

                        Just id ->
                            [ ( "Каталог", catalog Nothing ), ( Category.label id, catalog category ) ]

                Product id ->
                    [ ( "Каталог", catalog Nothing )
                    , ( productName id |> Maybe.withDefault "Товар", route )
                    ]

                Gallery ->
                    [ ( "Галерея", Gallery ) ]

                Favorites ->
                    [ ( "Обране", Favorites ) ]

                Cart ->
                    [ ( "Кошик", Cart ) ]

                Checkout ->
                    [ ( "Кошик", Cart ), ( "Оформлення замовлення", Checkout ) ]

                Orders ->
                    [ ( "Мої замовлення", Orders ) ]

                Contacts ->
                    [ ( "Контакти", Contacts ) ]

                NotFound ->
                    [ ( "Сторінку не знайдено", NotFound ) ]
           )
