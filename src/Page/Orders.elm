module Page.Orders exposing (view)

import Component.Status as Status
import Data.Format as Format
import Data.Order as Order exposing (Order)
import Data.Session exposing (Session)
import Html exposing (Html, a, article, div, h1, h2, li, p, span, text, ul)
import Html.Attributes exposing (class, href)
import Route
import Time


view : Time.Zone -> Session -> Html msg
view zone session =
    div []
        [ h1 [ class "h3 mb-3" ] [ text "Мої замовлення" ]
        , if List.isEmpty session.orders then
            div []
                [ Status.empty "Ви ще нічого не замовляли."
                , div [ class "text-center" ] [ a [ href (Route.href (Route.catalog Nothing)), class "btn btn-primary" ] [ text "До каталогу" ] ]
                ]

          else
            div [ class "d-grid gap-3" ] (List.map (viewOrder zone) session.orders)
        ]


viewOrder : Time.Zone -> Order -> Html msg
viewOrder zone order =
    article [ class "card" ]
        [ div [ class "card-body" ]
            [ div [ class "d-flex flex-wrap justify-content-between gap-2 mb-2" ]
                [ h2 [ class "h6 mb-0" ] [ text ("Замовлення № " ++ order.id) ]
                , span [ class "text-muted small" ] [ text (Format.dateTime zone order.createdAt) ]
                ]
            , ul [ class "list-unstyled small mb-2" ]
                (List.map
                    (\line ->
                        li [ class "d-flex justify-content-between gap-2" ]
                            [ a [ href (Route.href (Route.Product line.productId)), class "text-truncate" ]
                                [ text (line.name ++ " × " ++ String.fromInt line.quantity) ]
                            , span [ class "text-nowrap" ] [ text (Format.price (line.price * line.quantity)) ]
                            ]
                    )
                    order.lines
                )
            , p [ class "small text-muted mb-1" ]
                [ text
                    (Order.deliveryLabel order.contact.delivery
                        ++ (if String.isEmpty order.contact.address then
                                ""

                            else
                                ": " ++ order.contact.address
                           )
                    )
                ]
            , div [ class "d-flex justify-content-between border-top pt-2 fw-semibold" ]
                [ span [] [ text ("Товарів: " ++ String.fromInt (Order.itemCount order)) ]
                , span [] [ text (Format.price (Order.total order)) ]
                ]
            ]
        ]
