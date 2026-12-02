module Page.Catalog exposing (Config, Model, Msg, filtersChanged, init, reset, update, view)

import Component.Pagination as Pagination
import Component.ProductCard as ProductCard
import Component.Status as Status
import Data.Catalog as Catalog exposing (Sort)
import Data.Category as Category
import Data.Product exposing (Product)
import Data.Remote exposing (Remote(..))
import Data.Session exposing (Session)
import Html exposing (Html, button, div, h1, input, label, option, p, select, text)
import Html.Attributes exposing (attribute, class, for, id, placeholder, selected, type_, value)
import Html.Events exposing (onClick, onInput)
import Html.Lazy exposing (lazy7)
import Process
import Route exposing (CatalogQuery)
import Task


type alias Model =
    { search : String
    , applied : String
    , ticket : Int
    , sort : Sort
    }


type Msg
    = SearchInput String
    | SearchSettled Int
    | SortChanged String


type alias Config msg =
    { toMsg : Msg -> msg
    , onCategory : String -> msg
    , onPage : Int -> msg
    , onReset : msg
    , onFavorite : Int -> msg
    , onAddToCart : Int -> msg
    , onRetry : msg
    }


debounceMillis : Float
debounceMillis =
    250


init : Model
init =
    { search = ""
    , applied = ""
    , ticket = 0
    , sort = Catalog.NameAsc
    }


reset : Model -> Model
reset model =
    { init | ticket = model.ticket + 1 }


filtersChanged : Model -> Model -> Bool
filtersChanged before after =
    before.applied /= after.applied || before.sort /= after.sort


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        SearchInput searchValue ->
            let
                ticket =
                    model.ticket + 1
            in
            ( { model | search = searchValue, ticket = ticket }
            , Process.sleep debounceMillis |> Task.perform (\_ -> SearchSettled ticket)
            )

        SearchSettled ticket ->
            if ticket == model.ticket then
                ( { model | applied = model.search }, Cmd.none )

            else
                ( model, Cmd.none )

        SortChanged sortValue ->
            ( { model | sort = Catalog.sortFromString sortValue }, Cmd.none )


view : Config msg -> Session -> Remote (List Product) -> CatalogQuery -> Model -> Html msg
view config session products query model =
    div []
        [ h1 [ class "h3 mb-3" ] [ text (title query.category) ]
        , toolbar config query.category model
        , case products of
            Loading ->
                Status.loading

            Failed message ->
                Status.failure message config.onRetry

            Loaded all ->
                lazy7 results config session all query.category query.page model.applied model.sort
        ]


title : Maybe String -> String
title category =
    case category of
        Nothing ->
            "Каталог сувенірів"

        Just id ->
            Category.label id


toolbar : Config msg -> Maybe String -> Model -> Html msg
toolbar config category model =
    div [ class "toolbar row g-2 mb-3" ]
        [ div [ class "col-12 col-md-5" ]
            [ label [ for "catalog-search", class "visually-hidden" ] [ text "Пошук" ]
            , input
                [ id "catalog-search"
                , type_ "search"
                , class "form-control"
                , placeholder "Пошук сувенірів…"
                , value model.search
                , onInput (SearchInput >> config.toMsg)
                ]
                []
            ]
        , div [ class "col-6 col-md-3" ]
            [ label [ for "catalog-category", class "visually-hidden" ] [ text "Категорія" ]
            , select [ id "catalog-category", class "form-select", onInput config.onCategory ]
                (option [ value "", selected (category == Nothing) ] [ text "Усі категорії" ]
                    :: List.map
                        (\entry -> option [ value entry.id, selected (category == Just entry.id) ] [ text entry.label ])
                        Category.all
                )
            ]
        , div [ class "col-6 col-md-3" ]
            [ label [ for "catalog-sort", class "visually-hidden" ] [ text "Сортування" ]
            , select [ id "catalog-sort", class "form-select", onInput (SortChanged >> config.toMsg) ]
                (List.map
                    (\( sort, name ) ->
                        option [ value (Catalog.sortToString sort), selected (sort == model.sort) ] [ text name ]
                    )
                    Catalog.sortOptions
                )
            ]
        , div [ class "col-12 col-md-1 d-grid" ]
            [ button
                [ type_ "button"
                , class "btn btn-outline-secondary"
                , attribute "aria-label" "Скинути фільтри"
                , attribute "title" "Скинути фільтри"
                , onClick config.onReset
                ]
                [ text "✕" ]
            ]
        ]


results : Config msg -> Session -> List Product -> Maybe String -> Int -> String -> Sort -> Html msg
results config session products category page search sort =
    let
        result =
            Catalog.run
                { search = search
                , category = category
                , sort = sort
                , page = page
                }
                products
    in
    div []
        [ p [ class "text-muted small", attribute "aria-live" "polite" ]
            [ text ("Знайдено: " ++ String.fromInt result.total) ]
        , if List.isEmpty result.items then
            Status.empty "Нічого не знайдено. Змініть запит або фільтри."

          else
            div [ class "product-grid mb-4" ]
                (List.map
                    (ProductCard.view
                        { onFavorite = config.onFavorite, onAddToCart = config.onAddToCart }
                        session
                    )
                    result.items
                )
        , Pagination.view
            { page = result.page
            , pages = result.pages
            , onPage = config.onPage
            }
        ]
