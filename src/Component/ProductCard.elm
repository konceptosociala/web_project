module Component.ProductCard exposing (Config, view)

import Data.Category as Category
import Data.Format as Format
import Data.Product exposing (Product)
import Data.Session as Session exposing (Session)
import Html exposing (Html, a, article, button, div, h3, img, span, text)
import Html.Attributes exposing (alt, attribute, class, href, src, type_)
import Html.Events exposing (onClick)
import Route

type alias Config msg =
    { onFavorite : Int -> msg
    , onAddToCart : Int -> msg
    }

view : Config msg -> Session -> Product -> Html msg
view config session product =
    let
        favorite =
            Session.isFavorite product.id session
    in
    article [ class "product-card card h-100" ]
        [ a [ href (Route.href (Route.Product product.id)), class "product-card__media" ]
            [ img
                [ src (List.head product.images |> Maybe.withDefault "")
                , alt product.name
                , attribute "loading" "lazy"
                , class "card-img-top"
                ]
                []
            ]
        , div [ class "card-body d-flex flex-column" ]
            [ span [ class "badge text-bg-light align-self-start mb-2" ] [ text (Category.label product.category) ]
            , h3 [ class "h6 card-title" ]
                [ a [ href (Route.href (Route.Product product.id)), class "stretched-link-off text-reset text-decoration-none" ]
                    [ text product.name ]
                ]
            , div [ class "d-flex justify-content-between align-items-center mt-auto pt-2" ]
                [ span [ class "fw-semibold" ] [ text (Format.price product.price) ]
                , span [ class "text-warning", attribute "aria-label" "Рейтинг" ] [ text ("★ " ++ Format.rating product.rating) ]
                ]
            ]
        , div [ class "card-footer d-flex gap-2 bg-transparent" ]
            [ button
                [ type_ "button"
                , class "btn btn-sm flex-grow-1"
                , class
                    (if favorite then
                        "btn-danger"

                     else
                        "btn-outline-danger"
                    )
                , attribute "aria-pressed"
                    (if favorite then
                        "true"

                     else
                        "false"
                    )
                , onClick (config.onFavorite product.id)
                ]
                [ text
                    (if favorite then
                        "♥ В обраному"

                     else
                        "♡ В обране"
                    )
                ]
            , button
                [ type_ "button"
                , class "btn btn-sm btn-primary flex-grow-1"
                , onClick (config.onAddToCart product.id)
                ]
                [ text "До кошика" ]
            ]
        ]
