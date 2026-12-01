module Page.Catalog exposing (Config, Model, Msg, init, resetPage, update, view)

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
import Process
import Task

type alias Model =
    { search : String
    , applied : String
    , ticket : Int
    , sort : Sort
    , page : Int
    }

type Msg
    = SearchInput String
    | SearchSettled Int
    | SortChanged String
    | PageChanged Int
    | Reset

type alias Config msg =
    { toMsg : Msg -> msg
    , onCategory : String -> msg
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
    , page = 1
    }

resetPage : Model -> Model
resetPage model =
    { model | page = 1 }

update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        SearchInput value ->
            let
                ticket =
                    model.ticket + 1
            in
            ( { model | search = value, ticket = ticket }
            , Process.sleep debounceMillis |> Task.perform (\_ -> SearchSettled ticket)
            )

        SearchSettled ticket ->
            if ticket == model.ticket then
                ( { model | applied = model.search, page = 1 }, Cmd.none )

            else
                ( model, Cmd.none )

        SortChanged value ->
            ( { model | sort = Catalog.sortFromString value, page = 1 }, Cmd.none )

        PageChanged page ->
            ( { model | page = page }, Cmd.none )

        Reset ->
            ( { init | ticket = model.ticket + 1 }, Cmd.none )

view : Config msg -> Session -> Remote (List Product) -> Maybe String -> Model -> Html msg
view config session products category model =
    div []
        [ h1 [ class "h3 mb-3" ] [ text (title category) ]
        , toolbar config category model
        , case products of
            Loading ->
                Status.loading

            Failed message ->
                Status.failure message config.onRetry

            Loaded all ->
                results config session category model all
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
            [ button [ type_ "button", class "btn btn-outline-secondary", attribute "aria-label" "Скинути фільтри", onClick (config.toMsg Reset) ] [ text "✕" ] ]
        ]

results : Config msg -> Session -> Maybe String -> Model -> List Product -> Html msg
results config session category model products =
    let
        page =
            Catalog.run
                { search = model.applied
                , category = category
                , sort = model.sort
                , page = model.page
                }
                products
    in
    div []
        [ p [ class "text-muted small", attribute "aria-live" "polite" ]
            [ text ("Знайдено: " ++ String.fromInt page.total) ]
        , if List.isEmpty page.items then
            Status.empty "Нічого не знайдено. Змініть запит або фільтри."

          else
            div [ class "product-grid mb-4" ]
                (List.map
                    (ProductCard.view
                        { onFavorite = config.onFavorite, onAddToCart = config.onAddToCart }
                        session
                    )
                    page.items
                )
        , Pagination.view
            { page = page.page
            , pages = page.pages
            , onPage = PageChanged >> config.toMsg
            }
        ]
