module Main exposing (main)

import Api
import Browser
import Browser.Dom as Dom
import Browser.Events
import Browser.Navigation as Nav
import Component.Auth as Auth
import Component.Breadcrumbs as Breadcrumbs
import Component.Header as Header
import Component.Lightbox as Lightbox
import Component.SideMenu as SideMenu
import Component.Slider as Slider
import Component.Status as Status
import Data.Order exposing (Contact, Order)
import Data.Product exposing (Product)
import Data.Remote as Remote exposing (Remote(..))
import Data.Session as Session exposing (Session)
import Data.Slide as Slide
import Data.User as User exposing (User)
import Dict
import Html exposing (Html, button, div, h1, main_, p, text)
import Html.Attributes exposing (attribute, class, classList, id, type_)
import Html.Events exposing (onClick)
import Html.Lazy exposing (lazy2, lazy3)
import Http
import Json.Decode as Decode exposing (Decoder)
import Page.About as About
import Page.Cart as Cart
import Page.Catalog as Catalog
import Page.Checkout as Checkout
import Page.Contacts as Contacts
import Page.Favorites as Favorites
import Page.Gallery as Gallery
import Page.Home as Home
import Page.Orders as Orders
import Page.Product as ProductPage
import Ports
import Process
import Route exposing (Route)
import Task
import Time
import Url exposing (Url)


type alias Model =
    { key : Nav.Key
    , url : Url
    , route : Route
    , zone : Time.Zone
    , products : Remote (List Product)
    , session : Session
    , user : Maybe User
    , catalog : Catalog.Model
    , checkout : Checkout.Model
    , auth : Auth.Model
    , slide : Int
    , slideTimer : Int
    , dropdown : Maybe String
    , navOpen : Bool
    , sideOpen : Bool
    , lightbox : Maybe String
    }


type Msg
    = NoOp
    | UrlRequested Browser.UrlRequest
    | UrlChanged Url
    | GotZone Time.Zone
    | GotProducts (Result Http.Error (List Product))
    | Retry
    | CatalogMsg Catalog.Msg
    | CategoryChosen String
    | CatalogPage Int
    | CatalogReset
    | ToggleFavorite Int
    | AddToCart Int
    | SetQuantity Int Int
    | RemoveFromCart Int
    | CheckoutMsg Checkout.Msg
    | PlaceOrder Contact Time.Posix
    | AuthMsg Auth.Msg
    | UserChanged Decode.Value
    | AuthFailed String
    | AutoSlide Int
    | NextSlide
    | PrevSlide
    | SelectSlide Int
    | ToggleNav
    | ToggleSide
    | ToggleDropdown String
    | OpenImage String
    | ClosePopups
    | CloseOverlays


main : Program Decode.Value Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        , onUrlRequest = UrlRequested
        , onUrlChange = UrlChanged
        }


init : Decode.Value -> Url -> Nav.Key -> ( Model, Cmd Msg )
init flags url key =
    let
        route =
            Route.fromUrl url
    in
    ( { key = key
      , url = url
      , route = route
      , zone = Time.utc
      , products = Loading
      , session = Session.decode flags
      , user = Nothing
      , catalog = Catalog.init
      , checkout = Checkout.init
      , auth = Auth.init
      , slide = 0
      , slideTimer = 0
      , dropdown = Nothing
      , navOpen = False
      , sideOpen = False
      , lightbox = Nothing
      }
    , Cmd.batch
        [ Api.getProducts GotProducts
        , Task.perform GotZone Time.here
        , scheduleSlide 0
        ]
    )


slideCount : Int
slideCount =
    List.length Slide.all


slideInterval : Float
slideInterval =
    6000


scheduleSlide : Int -> Cmd Msg
scheduleSlide timer =
    Process.sleep slideInterval |> Task.perform (\_ -> AutoSlide timer)


showSlide : Int -> Model -> ( Model, Cmd Msg )
showSlide index model =
    let
        timer =
            model.slideTimer + 1
    in
    ( { model | slide = modBy slideCount index, slideTimer = timer }, scheduleSlide timer )


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.batch
        [ Ports.authChanged UserChanged
        , Ports.authFailed AuthFailed
        , Browser.Events.onKeyDown escapeDecoder
        , if model.dropdown /= Nothing || Auth.isOpen model.auth then
            Browser.Events.onMouseDown (outsideClickDecoder [ "main-menu__item--has-sub", "account" ])

          else
            Sub.none
        ]


escapeDecoder : Decoder Msg
escapeDecoder =
    Decode.field "key" Decode.string
        |> Decode.andThen
            (\key ->
                if key == "Escape" then
                    Decode.succeed CloseOverlays

                else
                    Decode.fail "ignored"
            )


outsideClickDecoder : List String -> Decoder Msg
outsideClickDecoder classes =
    Decode.field "target" (isInside classes)
        |> Decode.andThen
            (\inside ->
                if inside then
                    Decode.fail "click inside a popup"

                else
                    Decode.succeed ClosePopups
            )


isInside : List String -> Decoder Bool
isInside classes =
    Decode.oneOf
        [ Decode.field "className" Decode.string
            |> Decode.andThen
                (\names ->
                    if List.any (\name -> List.member name classes) (String.words names) then
                        Decode.succeed True

                    else
                        Decode.fail "no match"
                )
        , Decode.field "parentNode" (Decode.lazy (\_ -> isInside classes))
        , Decode.succeed False
        ]


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        NoOp ->
            ( model, Cmd.none )

        UrlRequested request ->
            case request of
                Browser.Internal url ->
                    ( model, Nav.pushUrl model.key (Url.toString url) )

                Browser.External href ->
                    ( model, Nav.load href )

        UrlChanged url ->
            let
                route =
                    Route.fromUrl url
            in
            ( { model
                | url = url
                , route = route
                , checkout =
                    if route == Route.Checkout then
                        Checkout.enter model.user model.checkout

                    else
                        model.checkout
                , dropdown = Nothing
                , auth = Auth.close model.auth
                , navOpen = False
                , sideOpen = False
                , lightbox = Nothing
              }
            , scrollContentToTop
            )

        GotZone zone ->
            ( { model | zone = zone }, Cmd.none )

        GotProducts result ->
            ( { model | products = Remote.fromResult result }, Cmd.none )

        Retry ->
            ( { model | products = Loading }, Api.getProducts GotProducts )

        CatalogMsg subMsg ->
            let
                ( catalog, cmd ) =
                    Catalog.update subMsg model.catalog

                backToFirstPage =
                    case model.route of
                        Route.Catalog query ->
                            if query.page > 1 && Catalog.filtersChanged model.catalog catalog then
                                Nav.replaceUrl model.key (Route.href (Route.Catalog { query | page = 1 }))

                            else
                                Cmd.none

                        _ ->
                            Cmd.none
            in
            ( { model | catalog = catalog }, Cmd.batch [ Cmd.map CatalogMsg cmd, backToFirstPage ] )

        CategoryChosen value ->
            ( model
            , Nav.pushUrl model.key
                (Route.href
                    (Route.catalog
                        (if String.isEmpty value then
                            Nothing

                         else
                            Just value
                        )
                    )
                )
            )

        CatalogPage page ->
            case model.route of
                Route.Catalog query ->
                    ( model, Nav.pushUrl model.key (Route.href (Route.Catalog { query | page = page })) )

                _ ->
                    ( model, Cmd.none )

        CatalogReset ->
            ( { model | catalog = Catalog.reset model.catalog }
            , Nav.pushUrl model.key (Route.href (Route.catalog Nothing))
            )

        ToggleFavorite id ->
            updateSession (Session.toggleFavorite id) model

        AddToCart id ->
            updateSession (Session.addToCart id) model

        SetQuantity id quantity ->
            updateSession (Session.setQuantity id quantity) model

        RemoveFromCart id ->
            updateSession (Session.removeFromCart id) model

        CheckoutMsg subMsg ->
            let
                ( checkout, submitted ) =
                    Checkout.update subMsg model.checkout
            in
            ( { model | checkout = checkout }
            , case submitted of
                Just contact ->
                    Task.perform (PlaceOrder contact) Time.now

                Nothing ->
                    Cmd.none
            )

        PlaceOrder contact time ->
            case buildOrder contact time model of
                Just order ->
                    let
                        ( saved, cmd ) =
                            updateSession (Session.placeOrder order)
                                { model | checkout = Checkout.orderPlaced order.id model.checkout }
                    in
                    ( saved, Cmd.batch [ cmd, scrollContentToTop ] )

                Nothing ->
                    ( model, Cmd.none )

        AuthMsg subMsg ->
            let
                ( auth, cmd ) =
                    Auth.update subMsg model.auth
            in
            ( { model | auth = auth }, Cmd.map AuthMsg cmd )

        UserChanged value ->
            let
                user =
                    Decode.decodeValue (Decode.nullable User.decoder) value
                        |> Result.withDefault Nothing
            in
            ( { model
                | user = user
                , auth =
                    if user == Nothing then
                        model.auth

                    else
                        Auth.signedIn model.auth
                , checkout = Checkout.prefill user model.checkout
              }
            , Cmd.none
            )

        AuthFailed message ->
            ( { model | auth = Auth.failed message model.auth }, Cmd.none )

        AutoSlide timer ->
            if timer == model.slideTimer then
                ( { model | slide = modBy slideCount (model.slide + 1) }, scheduleSlide timer )

            else
                ( model, Cmd.none )

        NextSlide ->
            showSlide (model.slide + 1) model

        PrevSlide ->
            showSlide (model.slide - 1) model

        SelectSlide index ->
            showSlide index model

        ToggleNav ->
            ( { model | navOpen = not model.navOpen }, Cmd.none )

        ToggleSide ->
            ( { model | sideOpen = not model.sideOpen }, Cmd.none )

        ToggleDropdown key ->
            ( { model
                | dropdown =
                    if model.dropdown == Just key then
                        Nothing

                    else
                        Just key
              }
            , Cmd.none
            )

        OpenImage image ->
            ( { model | lightbox = Just image }, Cmd.none )

        ClosePopups ->
            ( { model | dropdown = Nothing, auth = Auth.close model.auth }, Cmd.none )

        CloseOverlays ->
            ( { model
                | lightbox = Nothing
                , dropdown = Nothing
                , navOpen = False
                , sideOpen = False
                , auth = Auth.close model.auth
              }
            , Cmd.none
            )


updateSession : (Session -> Session) -> Model -> ( Model, Cmd Msg )
updateSession change model =
    let
        session =
            change model.session
    in
    ( { model | session = session }, Ports.saveSession (Session.encode session) )


buildOrder : Contact -> Time.Posix -> Model -> Maybe Order
buildOrder contact time model =
    case model.products of
        Loaded products ->
            let
                lines =
                    List.filterMap
                        (\product ->
                            Dict.get product.id model.session.cart
                                |> Maybe.map
                                    (\quantity ->
                                        { productId = product.id
                                        , name = product.name
                                        , price = product.price
                                        , quantity = quantity
                                        }
                                    )
                        )
                        products
            in
            if List.isEmpty lines then
                Nothing

            else
                Just
                    { id = orderId time
                    , createdAt = time
                    , lines = lines
                    , contact = contact
                    }

        _ ->
            Nothing


orderId : Time.Posix -> String
orderId time =
    Time.posixToMillis time
        // 100
        |> modBy 100000000
        |> String.fromInt
        |> String.padLeft 8 '0'


scrollContentToTop : Cmd Msg
scrollContentToTop =
    Task.attempt (\_ -> NoOp) (Dom.setViewportOf contentId 0 0)


contentId : String
contentId =
    "content"


homeConfig : Home.Config Msg
homeConfig =
    { onFavorite = ToggleFavorite, onAddToCart = AddToCart, onRetry = Retry }


catalogConfig : Catalog.Config Msg
catalogConfig =
    { toMsg = CatalogMsg
    , onCategory = CategoryChosen
    , onPage = CatalogPage
    , onReset = CatalogReset
    , onFavorite = ToggleFavorite
    , onAddToCart = AddToCart
    , onRetry = Retry
    }


galleryConfig : Gallery.Config Msg
galleryConfig =
    { onOpenImage = OpenImage, onRetry = Retry }


favoritesConfig : Favorites.Config Msg
favoritesConfig =
    { onFavorite = ToggleFavorite, onAddToCart = AddToCart, onRetry = Retry }


cartConfig : Cart.Config Msg
cartConfig =
    { onQuantity = SetQuantity, onRemove = RemoveFromCart, onRetry = Retry }


checkoutConfig : Checkout.Config Msg
checkoutConfig =
    { toMsg = CheckoutMsg, onRetry = Retry }


view : Model -> Browser.Document Msg
view model =
    { title = "Сувенірна крамниця"
    , body =
        [ div [ class "app" ]
            [ viewHeader model
            , div [ class "app__body" ]
                [ SideMenu.view model.route model.sideOpen
                , div [ class "backdrop", classList [ ( "is-visible", model.sideOpen ) ], onClick ToggleSide ] []
                , main_ [ class "app__main" ]
                    [ viewCrumbs model
                    , div [ id contentId, class "content" ] [ viewPage model ]
                    ]
                ]
            , Lightbox.view CloseOverlays model.lightbox
            ]
        ]
    }


viewHeader : Model -> Html Msg
viewHeader model =
    Header.view
        { route = model.route
        , slider =
            Slider.view
                { index = model.slide
                , onPrev = PrevSlide
                , onNext = NextSlide
                , onSelect = SelectSlide
                }
                Slide.all
        , account = Auth.view { toMsg = AuthMsg } model.user model.auth
        , dropdown = model.dropdown
        , navOpen = model.navOpen
        , favoritesCount = List.length (Session.favoriteIds model.session)
        , cartCount = Session.cartCount model.session
        , onToggleNav = ToggleNav
        , onToggleDropdown = ToggleDropdown
        }


viewCrumbs : Model -> Html Msg
viewCrumbs model =
    div [ class "app__crumbs" ]
        [ button [ type_ "button", class "side-toggle btn btn-sm btn-outline-secondary", attribute "aria-label" "Відкрити меню", onClick ToggleSide ] [ text "☰" ]
        , Breadcrumbs.view (Route.crumbs (productName model.products) model.route)
        ]


productName : Remote (List Product) -> Int -> Maybe String
productName products id =
    findProduct products id |> Maybe.map .name


findProduct : Remote (List Product) -> Int -> Maybe Product
findProduct products id =
    case products of
        Loaded all ->
            all
                |> List.filter (\product -> product.id == id)
                |> List.head

        _ ->
            Nothing


viewPage : Model -> Html Msg
viewPage model =
    case model.route of
        Route.Home ->
            lazy3 Home.view homeConfig model.session model.products

        Route.About ->
            About.view

        Route.Catalog query ->
            Catalog.view catalogConfig model.session model.products query model.catalog

        Route.Product id ->
            viewProduct model id

        Route.Gallery ->
            lazy2 Gallery.view galleryConfig model.products

        Route.Favorites ->
            lazy3 Favorites.view favoritesConfig model.session model.products

        Route.Cart ->
            Cart.view cartConfig model.session model.products

        Route.Checkout ->
            Checkout.view checkoutConfig model.session model.products model.checkout

        Route.Orders ->
            Orders.view model.zone model.session

        Route.Contacts ->
            Contacts.view

        Route.NotFound ->
            notFound


viewProduct : Model -> Int -> Html Msg
viewProduct model id =
    case model.products of
        Loading ->
            Status.loading

        Failed message ->
            Status.failure message Retry

        Loaded _ ->
            case findProduct model.products id of
                Just product ->
                    ProductPage.view
                        { onFavorite = ToggleFavorite, onAddToCart = AddToCart, onOpenImage = OpenImage }
                        model.session
                        (Url.toString model.url)
                        product

                Nothing ->
                    notFound


notFound : Html msg
notFound =
    div [ class "text-center py-5" ]
        [ h1 [ class "h3" ] [ text "Сторінку не знайдено" ]
        , p [ class "text-muted" ] [ text "Перевірте адресу або поверніться на головну." ]
        ]
