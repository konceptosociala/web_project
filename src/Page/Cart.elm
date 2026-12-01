module Page.Cart exposing (Config, view)

import Component.Status as Status
import Data.Format as Format
import Data.Product exposing (Product)
import Data.Remote exposing (Remote(..))
import Data.Session exposing (Session)
import Dict
import Html exposing (Html, a, button, div, h1, img, span, text)
import Html.Attributes exposing (alt, attribute, class, href, src, type_)
import Html.Events exposing (onClick)
import Route

type alias Config msg =
    { onQuantity : Int -> Int -> msg
    , onRemove : Int -> msg
    , onCheckout : msg
    , onRetry : msg
    , orderPlaced : Bool
    }

view : Config msg -> Session -> Remote (List Product) -> Html msg
view config session products =
    div []
        [ h1 [ class "h3 mb-3" ] [ text "Кошик" ]
        , if config.orderPlaced then
            div [ class "alert alert-success", attribute "role" "status" ] [ text "Дякуємо за замовлення! Ми зв'яжемося з вами найближчим часом." ]

          else
            text ""
        , case products of
            Loading ->
                Status.loading

            Failed message ->
                Status.failure message config.onRetry

            Loaded all ->
                lines config session all
        ]

lines : Config msg -> Session -> List Product -> Html msg
lines config session products =
    let
        entries =
            products
                |> List.filterMap
                    (\product -> Dict.get product.id session.cart |> Maybe.map (\quantity -> ( product, quantity )))

        total =
            List.sum (List.map (\( product, quantity ) -> product.price * quantity) entries)
    in
    if List.isEmpty entries then
        div []
            [ Status.empty "Кошик порожній."
            , div [ class "text-center" ] [ a [ href (Route.href (Route.Catalog Nothing)), class "btn btn-primary" ] [ text "До каталогу" ] ]
            ]

    else
        div []
            [ div [ class "cart-lines" ] (List.map (line config) entries)
            , div [ class "d-flex flex-wrap justify-content-between align-items-center gap-3 mt-3" ]
                [ span [ class "fs-5 fw-semibold" ] [ text ("Разом: " ++ Format.price total) ]
                , button [ type_ "button", class "btn btn-primary", onClick config.onCheckout ] [ text "Оформити замовлення" ]
                ]
            ]

line : Config msg -> ( Product, Int ) -> Html msg
line config ( product, quantity ) =
    div [ class "cart-line" ]
        [ img [ src (List.head product.images |> Maybe.withDefault ""), alt product.name, class "cart-line__image" ] []
        , div [ class "cart-line__info" ]
            [ a [ href (Route.href (Route.Product product.id)), class "fw-semibold text-reset text-decoration-none" ] [ text product.name ]
            , div [ class "text-muted small" ] [ text (Format.price product.price) ]
            ]
        , div [ class "btn-group btn-group-sm", attribute "role" "group", attribute "aria-label" "Кількість" ]
            [ button [ type_ "button", class "btn btn-outline-secondary", attribute "aria-label" "Менше", onClick (config.onQuantity product.id (quantity - 1)) ] [ text "−" ]
            , span [ class "btn btn-outline-secondary disabled" ] [ text (String.fromInt quantity) ]
            , button [ type_ "button", class "btn btn-outline-secondary", attribute "aria-label" "Більше", onClick (config.onQuantity product.id (quantity + 1)) ] [ text "+" ]
            ]
        , span [ class "cart-line__sum fw-semibold" ] [ text (Format.price (product.price * quantity)) ]
        , button [ type_ "button", class "btn btn-sm btn-outline-danger", attribute "aria-label" "Видалити", onClick (config.onRemove product.id) ] [ text "✕" ]
        ]
