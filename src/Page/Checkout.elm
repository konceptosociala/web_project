module Page.Checkout exposing (Config, Model, Msg, enter, init, orderPlaced, prefill, update, view)

import Component.Status as Status
import Data.Format as Format
import Data.Order as Order exposing (Contact, Delivery(..))
import Data.Product exposing (Product)
import Data.Remote exposing (Remote(..))
import Data.Session exposing (Session)
import Data.User exposing (User)
import Dict exposing (Dict)
import Html exposing (Html, a, button, div, form, h1, h2, input, label, li, option, p, select, span, text, textarea, ul)
import Html.Attributes exposing (attribute, class, classList, for, href, id, novalidate, placeholder, rows, selected, type_, value)
import Html.Events exposing (onInput, onSubmit)
import Route


type alias Model =
    { form : Form
    , errors : Dict String String
    , submitted : Bool
    , placed : Maybe String
    }


type alias Form =
    { name : String
    , phone : String
    , email : String
    , delivery : Delivery
    , address : String
    , comment : String
    }


type Field
    = Name
    | Phone
    | Email
    | Address
    | Comment


type Msg
    = Input Field String
    | DeliveryChanged String
    | Submit


type alias Config msg =
    { toMsg : Msg -> msg
    , onRetry : msg
    }


init : Model
init =
    { form =
        { name = ""
        , phone = ""
        , email = ""
        , delivery = NovaPoshta
        , address = ""
        , comment = ""
        }
    , errors = Dict.empty
    , submitted = False
    , placed = Nothing
    }


enter : Maybe User -> Model -> Model
enter maybeUser model =
    prefill maybeUser { model | placed = Nothing }


prefill : Maybe User -> Model -> Model
prefill maybeUser model =
    let
        current =
            model.form

        fill fieldValue accountValue =
            if String.isEmpty fieldValue then
                Maybe.withDefault "" accountValue

            else
                fieldValue
    in
    case maybeUser of
        Just user ->
            { model
                | form =
                    { current
                        | name = fill current.name (Just user.name)
                        , email = fill current.email user.email
                    }
            }

        Nothing ->
            model


orderPlaced : String -> Model -> Model
orderPlaced orderId model =
    { model
        | form = init.form
        , errors = Dict.empty
        , submitted = False
        , placed = Just orderId
    }


update : Msg -> Model -> ( Model, Maybe Contact )
update msg model =
    case msg of
        Input field fieldValue ->
            ( revalidate { model | form = setField field fieldValue model.form }, Nothing )

        DeliveryChanged raw ->
            let
                current =
                    model.form
            in
            ( revalidate { model | form = { current | delivery = Order.deliveryFromString raw |> Maybe.withDefault current.delivery } }
            , Nothing
            )

        Submit ->
            case validate model.form of
                Ok contact ->
                    ( { model | errors = Dict.empty, submitted = True }, Just contact )

                Err errors ->
                    ( { model | errors = errors, submitted = True }, Nothing )


revalidate : Model -> Model
revalidate model =
    if model.submitted then
        case validate model.form of
            Ok _ ->
                { model | errors = Dict.empty }

            Err errors ->
                { model | errors = errors }

    else
        model


setField : Field -> String -> Form -> Form
setField field fieldValue form =
    case field of
        Name ->
            { form | name = fieldValue }

        Phone ->
            { form | phone = fieldValue }

        Email ->
            { form | email = fieldValue }

        Address ->
            { form | address = fieldValue }

        Comment ->
            { form | comment = String.left maxCommentLength fieldValue }


maxCommentLength : Int
maxCommentLength =
    500


validate : Form -> Result (Dict String String) Contact
validate form =
    let
        name =
            String.trim form.name

        phone =
            String.trim form.phone

        email =
            String.trim form.email

        address =
            String.trim form.address

        errors =
            List.filterMap identity
                [ check (String.length name < 2) Name "Вкажіть ім'я та прізвище."
                , check (not (isPhone phone)) Phone "Вкажіть телефон у форматі +380 XX XXX XX XX."
                , check (not (isEmail email)) Email "Вкажіть коректну електронну пошту."
                , check (form.delivery /= Pickup && String.length address < 3) Address (addressError form.delivery)
                ]
    in
    if List.isEmpty errors then
        Ok
            { name = name
            , phone = phone
            , email = email
            , delivery = form.delivery
            , address =
                if form.delivery == Pickup then
                    ""

                else
                    address
            , comment = String.trim form.comment
            }

    else
        Err (Dict.fromList errors)


check : Bool -> Field -> String -> Maybe ( String, String )
check failedCheck field message =
    if failedCheck then
        Just ( fieldId field, message )

    else
        Nothing


isPhone : String -> Bool
isPhone raw =
    let
        allowed char =
            Char.isDigit char || List.member char [ '+', ' ', '-', '(', ')' ]

        digits =
            String.filter Char.isDigit raw
    in
    String.all allowed raw
        && (String.length digits == 10 && String.startsWith "0" digits || String.length digits == 12 && String.startsWith "380" digits)


isEmail : String -> Bool
isEmail raw =
    case String.split "@" raw of
        [ local, domain ] ->
            not (String.isEmpty local)
                && not (String.contains " " raw)
                && (case String.split "." domain of
                        first :: second :: rest ->
                            List.all (not << String.isEmpty) (first :: second :: rest)

                        _ ->
                            False
                   )

        _ ->
            False


addressError : Delivery -> String
addressError delivery =
    case delivery of
        NovaPoshta ->
            "Вкажіть місто та номер відділення."

        _ ->
            "Вкажіть адресу доставки."


fieldId : Field -> String
fieldId field =
    case field of
        Name ->
            "checkout-name"

        Phone ->
            "checkout-phone"

        Email ->
            "checkout-email"

        Address ->
            "checkout-address"

        Comment ->
            "checkout-comment"


view : Config msg -> Session -> Remote (List Product) -> Model -> Html msg
view config session products model =
    div []
        [ h1 [ class "h3 mb-3" ] [ text "Оформлення замовлення" ]
        , case ( model.placed, products ) of
            ( Just orderId, _ ) ->
                success orderId

            ( Nothing, Loading ) ->
                Status.loading

            ( Nothing, Failed message ) ->
                Status.failure message config.onRetry

            ( Nothing, Loaded all ) ->
                let
                    lines =
                        cartLines session all
                in
                if List.isEmpty lines then
                    div []
                        [ Status.empty "Кошик порожній — немає чого оформлювати."
                        , div [ class "text-center" ] [ a [ href (Route.href (Route.catalog Nothing)), class "btn btn-primary" ] [ text "До каталогу" ] ]
                        ]

                else
                    div [ class "row g-4" ]
                        [ div [ class "col-12 col-lg-7" ] [ viewForm config model ]
                        , div [ class "col-12 col-lg-5" ] [ summary lines ]
                        ]
        ]


cartLines : Session -> List Product -> List ( Product, Int )
cartLines session products =
    List.filterMap
        (\product -> Dict.get product.id session.cart |> Maybe.map (Tuple.pair product))
        products


success : String -> Html msg
success orderId =
    div [ class "alert alert-success", attribute "role" "status" ]
        [ p [ class "mb-2" ] [ text ("Дякуємо! Замовлення № " ++ orderId ++ " оформлено. Ми зв'яжемося з вами найближчим часом.") ]
        , a [ href (Route.href Route.Orders), class "alert-link" ] [ text "Переглянути мої замовлення" ]
        ]


viewForm : Config msg -> Model -> Html msg
viewForm config model =
    form [ class "checkout-form", novalidate True, onSubmit (config.toMsg Submit) ]
        [ textField config model Name "Ім'я та прізвище" "text" "name" model.form.name
        , div [ class "row g-3" ]
            [ div [ class "col-12 col-sm-6" ] [ textField config model Phone "Телефон" "tel" "tel" model.form.phone ]
            , div [ class "col-12 col-sm-6" ] [ textField config model Email "Пошта" "email" "email" model.form.email ]
            ]
        , div [ class "mb-3" ]
            [ label [ for "checkout-delivery", class "form-label" ] [ text "Доставка" ]
            , select [ id "checkout-delivery", class "form-select", onInput (DeliveryChanged >> config.toMsg) ]
                (List.map
                    (\delivery ->
                        option
                            [ value (Order.deliveryToString delivery), selected (delivery == model.form.delivery) ]
                            [ text (Order.deliveryLabel delivery) ]
                    )
                    Order.deliveries
                )
            ]
        , case model.form.delivery of
            Pickup ->
                p [ class "text-muted small" ] [ text "Забрати замовлення можна в крамниці: м. Київ, вул. Сковороди, 2." ]

            NovaPoshta ->
                textField config model Address "Місто та відділення" "text" "off" model.form.address

            Courier ->
                textField config model Address "Адреса доставки" "text" "street-address" model.form.address
        , div [ class "mb-3" ]
            [ label [ for (fieldId Comment), class "form-label" ] [ text "Коментар (необов'язково)" ]
            , textarea
                [ id (fieldId Comment)
                , class "form-control"
                , rows 3
                , value model.form.comment
                , onInput (Input Comment >> config.toMsg)
                ]
                []
            , div [ class "form-text text-end" ]
                [ text (String.fromInt (String.length model.form.comment) ++ " / " ++ String.fromInt maxCommentLength) ]
            ]
        , button [ type_ "submit", class "btn btn-primary btn-lg w-100" ] [ text "Підтвердити замовлення" ]
        ]


textField : Config msg -> Model -> Field -> String -> String -> String -> String -> Html msg
textField config model field caption inputType autocompleteValue fieldValue =
    let
        key =
            fieldId field

        error =
            Dict.get key model.errors

        errorId =
            key ++ "-error"
    in
    div [ class "mb-3" ]
        [ label [ for key, class "form-label" ] [ text caption ]
        , input
            ([ id key
             , type_ inputType
             , class "form-control"
             , classList [ ( "is-invalid", error /= Nothing ) ]
             , value fieldValue
             , attribute "autocomplete" autocompleteValue
             , onInput (Input field >> config.toMsg)
             ]
                ++ (case field of
                        Phone ->
                            [ placeholder "+380 67 123 45 67" ]

                        _ ->
                            []
                   )
                ++ (case error of
                        Just _ ->
                            [ attribute "aria-invalid" "true", attribute "aria-describedby" errorId ]

                        Nothing ->
                            []
                   )
            )
            []
        , case error of
            Just message ->
                div [ id errorId, class "invalid-feedback" ] [ text message ]

            Nothing ->
                text ""
        ]


summary : List ( Product, Int ) -> Html msg
summary lines =
    div [ class "card" ]
        [ div [ class "card-body" ]
            [ h2 [ class "h5 card-title" ] [ text "Ваше замовлення" ]
            , ul [ class "list-unstyled mb-3" ]
                (List.map
                    (\( product, quantity ) ->
                        li [ class "d-flex justify-content-between gap-2 py-1" ]
                            [ span [ class "text-truncate" ] [ text (product.name ++ " × " ++ String.fromInt quantity) ]
                            , span [ class "text-nowrap" ] [ text (Format.price (product.price * quantity)) ]
                            ]
                    )
                    lines
                )
            , div [ class "d-flex justify-content-between border-top pt-2 fw-semibold" ]
                [ span [] [ text "Разом" ]
                , span [] [ text (Format.price (List.sum (List.map (\( product, quantity ) -> product.price * quantity) lines))) ]
                ]
            , a [ href (Route.href Route.Cart), class "btn btn-link px-0 mt-2" ] [ text "Змінити кошик" ]
            ]
        ]
