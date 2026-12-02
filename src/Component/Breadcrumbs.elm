module Component.Breadcrumbs exposing (view)

import Html exposing (Html, a, li, nav, ol, text)
import Html.Attributes exposing (attribute, class, href)
import Route exposing (Route)


view : List ( String, Route ) -> Html msg
view items =
    let
        lastIndex =
            List.length items - 1
    in
    nav [ attribute "aria-label" "Хлібні крихти", class "breadcrumbs" ]
        [ ol [ class "breadcrumb mb-0" ]
            (List.indexedMap (item lastIndex) items)
        ]


item : Int -> Int -> ( String, Route ) -> Html msg
item lastIndex index ( label, route ) =
    if index == lastIndex then
        li [ class "breadcrumb-item active", attribute "aria-current" "page" ] [ text label ]

    else
        li [ class "breadcrumb-item" ] [ a [ href (Route.href route) ] [ text label ] ]
