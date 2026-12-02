module Component.Lightbox exposing (view)

import Html exposing (Html, button, div, img, text)
import Html.Attributes exposing (alt, attribute, class, src, type_)
import Html.Events exposing (onClick)


view : msg -> Maybe String -> Html msg
view onClose maybeImage =
    case maybeImage of
        Nothing ->
            text ""

        Just image ->
            div
                [ class "lightbox"
                , attribute "role" "dialog"
                , attribute "aria-modal" "true"
                , onClick onClose
                ]
                [ button [ type_ "button", class "lightbox__close btn-close btn-close-white", attribute "aria-label" "Закрити", onClick onClose ] []
                , img [ src image, alt "Збільшене зображення" ] []
                ]
