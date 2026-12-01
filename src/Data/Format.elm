module Data.Format exposing (price, rating)

price : Int -> String
price amount =
    String.fromInt amount ++ " ₴"

rating : Float -> String
rating value =
    String.fromFloat value
