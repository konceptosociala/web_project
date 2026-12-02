module Data.Format exposing (dateTime, price, rating)

import Time


price : Int -> String
price amount =
    String.fromInt amount ++ " ₴"


rating : Float -> String
rating value =
    String.fromFloat value


dateTime : Time.Zone -> Time.Posix -> String
dateTime zone time =
    String.join "."
        [ pad (Time.toDay zone time)
        , pad (monthNumber (Time.toMonth zone time))
        , String.fromInt (Time.toYear zone time)
        ]
        ++ " "
        ++ pad (Time.toHour zone time)
        ++ ":"
        ++ pad (Time.toMinute zone time)


pad : Int -> String
pad =
    String.fromInt >> String.padLeft 2 '0'


monthNumber : Time.Month -> Int
monthNumber month =
    case month of
        Time.Jan ->
            1

        Time.Feb ->
            2

        Time.Mar ->
            3

        Time.Apr ->
            4

        Time.May ->
            5

        Time.Jun ->
            6

        Time.Jul ->
            7

        Time.Aug ->
            8

        Time.Sep ->
            9

        Time.Oct ->
            10

        Time.Nov ->
            11

        Time.Dec ->
            12
