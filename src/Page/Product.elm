module Page.Product exposing (Config, view)

import Component.Share as Share
import Data.Category as Category
import Data.Format as Format
import Data.Product as Product exposing (Product)
import Data.Session as Session exposing (Session)
import Html exposing (Html, button, div, h1, img, p, span, text)
import Html.Attributes exposing (alt, attribute, class, src, type_)
import Html.Events exposing (onClick)


type alias Config msg =
    { onFavorite : Int -> msg
    , onAddToCart : Int -> msg
    , onOpenImage : String -> msg
    }


view : Config msg -> Session -> String -> Product -> Html msg
view config session pageUrl product =
    let
        favorite =
            Session.isFavorite product.id session

        images =
            if List.isEmpty product.images then
                [ Product.placeholderImage ]

            else
                product.images
    in
    div [ class "product-page" ]
        [ div [ class "row g-4" ]
            [ div [ class "col-12 col-lg-7" ]
                [ div [ class "gallery gallery--compact" ]
                    (List.map
                        (\image ->
                            button [ type_ "button", class "gallery__item", onClick (config.onOpenImage image) ]
                                [ img [ src image, alt product.name, attribute "loading" "lazy" ] [] ]
                        )
                        images
                    )
                ]
            , div [ class "col-12 col-lg-5" ]
                [ span [ class "badge text-bg-light mb-2" ] [ text (Category.label product.category) ]
                , h1 [ class "h3" ] [ text product.name ]
                , p [ class "text-warning mb-2" ] [ text ("★ " ++ Format.rating product.rating) ]
                , p [] [ text product.description ]
                , p [ class "fs-4 fw-semibold" ] [ text (Format.price product.price) ]
                , div [ class "d-flex flex-wrap gap-2 mb-3" ]
                    [ button [ type_ "button", class "btn btn-primary", onClick (config.onAddToCart product.id) ] [ text "До кошика" ]
                    , button
                        [ type_ "button"
                        , class "btn"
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
                    ]
                , Share.view pageUrl product.name
                ]
            ]
        ]
