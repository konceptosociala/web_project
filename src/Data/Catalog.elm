module Data.Catalog exposing
    ( Page
    , Query
    , Sort(..)
    , run
    , sortFromString
    , sortOptions
    , sortToString
    )

import Data.Product exposing (Product)


type Sort
    = NameAsc
    | PriceAsc
    | PriceDesc
    | RatingDesc


type alias Query =
    { search : String
    , category : Maybe String
    , sort : Sort
    , page : Int
    }


type alias Page =
    { items : List Product
    , total : Int
    , page : Int
    , pages : Int
    }


perPage : Int
perPage =
    10


sortOptions : List ( Sort, String )
sortOptions =
    [ ( NameAsc, "За назвою" )
    , ( PriceAsc, "Спершу дешевші" )
    , ( PriceDesc, "Спершу дорожчі" )
    , ( RatingDesc, "За рейтингом" )
    ]


sortToString : Sort -> String
sortToString sort =
    case sort of
        NameAsc ->
            "name"

        PriceAsc ->
            "price-asc"

        PriceDesc ->
            "price-desc"

        RatingDesc ->
            "rating"


sortFromString : String -> Sort
sortFromString value =
    sortOptions
        |> List.map Tuple.first
        |> List.filter (\sort -> sortToString sort == value)
        |> List.head
        |> Maybe.withDefault NameAsc


run : Query -> List Product -> Page
run query products =
    let
        needle =
            String.toLower (String.trim query.search)

        matchesCategory product =
            case query.category of
                Nothing ->
                    True

                Just category ->
                    product.category == category

        matchesSearch product =
            String.isEmpty needle
                || String.contains needle (String.toLower (product.name ++ " " ++ product.description))

        filtered =
            products
                |> List.filter (\product -> matchesCategory product && matchesSearch product)
                |> sortBy query.sort

        total =
            List.length filtered

        pages =
            max 1 (ceiling (toFloat total / toFloat perPage))

        page =
            clamp 1 pages query.page
    in
    { items = filtered |> List.drop ((page - 1) * perPage) |> List.take perPage
    , total = total
    , page = page
    , pages = pages
    }


sortBy : Sort -> List Product -> List Product
sortBy sort products =
    case sort of
        NameAsc ->
            List.sortBy (.name >> String.toLower) products

        PriceAsc ->
            List.sortBy .price products

        PriceDesc ->
            List.sortBy (.price >> negate) products

        RatingDesc ->
            List.sortBy (.rating >> negate) products
