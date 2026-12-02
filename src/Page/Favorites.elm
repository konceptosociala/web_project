module Page.Favorites exposing (Config, view)

import Component.ProductCard as ProductCard
import Component.Status as Status
import Data.Product exposing (Product)
import Data.Remote exposing (Remote(..))
import Data.Session as Session exposing (Session)
import Html exposing (Html, div, h1, text)
import Html.Attributes exposing (class)


type alias Config msg =
    { onFavorite : Int -> msg
    , onAddToCart : Int -> msg
    , onRetry : msg
    }


view : Config msg -> Session -> Remote (List Product) -> Html msg
view config session products =
    div []
        [ h1 [ class "h3 mb-3" ] [ text "Обране" ]
        , case products of
            Loading ->
                Status.loading

            Failed message ->
                Status.failure message config.onRetry

            Loaded all ->
                let
                    favorites =
                        List.filter (\product -> Session.isFavorite product.id session) all
                in
                if List.isEmpty favorites then
                    Status.empty "У вас ще немає обраних сувенірів."

                else
                    div [ class "product-grid" ]
                        (List.map (ProductCard.view { onFavorite = config.onFavorite, onAddToCart = config.onAddToCart } session) favorites)
        ]
