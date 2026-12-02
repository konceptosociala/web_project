module Component.Share exposing (view)

import Html exposing (Html, a, div, span, text)
import Html.Attributes exposing (attribute, class, href, rel, target)
import Url


view : String -> String -> Html msg
view pageUrl title =
    let
        encodedUrl =
            Url.percentEncode pageUrl

        encodedTitle =
            Url.percentEncode title
    in
    div [ class "share d-flex flex-wrap align-items-center gap-2", attribute "aria-label" "Поділитися" ]
        [ span [ class "text-muted small" ] [ text "Поділитися:" ]
        , link "Facebook" ("https://www.facebook.com/sharer/sharer.php?u=" ++ encodedUrl)
        , link "Telegram" ("https://t.me/share/url?url=" ++ encodedUrl ++ "&text=" ++ encodedTitle)
        , link "X" ("https://twitter.com/intent/tweet?url=" ++ encodedUrl ++ "&text=" ++ encodedTitle)
        ]


link : String -> String -> Html msg
link label url =
    a
        [ href url
        , target "_blank"
        , rel "noopener noreferrer"
        , class "btn btn-outline-secondary btn-sm"
        ]
        [ text label ]
