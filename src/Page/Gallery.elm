module Page.Gallery exposing (Config, view)

import Component.Status as Status
import Data.Product exposing (Product)
import Data.Remote exposing (Remote(..))
import Html exposing (Html, button, div, h1, img, text)
import Html.Attributes exposing (alt, attribute, class, src, type_)
import Html.Events exposing (onClick)


type alias Config msg =
    { onOpenImage : String -> msg
    , onRetry : msg
    }


view : Config msg -> Remote (List Product) -> Html msg
view config products =
    div []
        [ h1 [ class "h3 mb-3" ] [ text "Галерея" ]
        , case products of
            Loading ->
                Status.loading

            Failed message ->
                Status.failure message config.onRetry

            Loaded all ->
                div [ class "gallery" ]
                    (all
                        |> List.concatMap (\product -> List.map (Tuple.pair product.name) product.images)
                        |> List.map (tile config)
                    )
        ]


tile : Config msg -> ( String, String ) -> Html msg
tile config ( name, image ) =
    button [ type_ "button", class "gallery__item", attribute "aria-label" ("Відкрити: " ++ name), onClick (config.onOpenImage image) ]
        [ img [ src image, alt name, attribute "loading" "lazy", attribute "decoding" "async" ] [] ]
