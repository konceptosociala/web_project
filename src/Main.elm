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
import Data.Product exposing (Product)
import Data.Remote as Remote exposing (Remote(..))
import Data.Session as Session exposing (Session)
import Data.Slide as Slide
import Html exposing (Html, button, div, h1, main_, p, text)
import Html.Attributes exposing (attribute, class, classList, id, type_)
import Html.Events exposing (onClick)
import Http
import Json.Decode as Decode
import Page.About as About
import Page.Cart as Cart
import Page.Catalog as Catalog
import Page.Contacts as Contacts
import Page.Favorites as Favorites
import Page.Gallery as Gallery
import Page.Home as Home
import Page.Product as ProductPage
import Ports
import Route exposing (Route)
import Task
import Time
import Url exposing (Url)

type alias Model =
    { key : Nav.Key
    , url : Url
    , route : Route
    , products : Remote (List Product)
    , session : Session
    , catalog : Catalog.Model
    , auth : Auth.Model
    , slide : Int
    , dropdown : Maybe String
    , navOpen : Bool
    , sideOpen : Bool
    , lightbox : Maybe String
    , orderPlaced : Bool
    }

type Msg
    = NoOp
    | UrlRequested Browser.UrlRequest
    | UrlChanged Url
    | GotProducts (Result Http.Error (List Product))
    | Retry
    | CatalogMsg Catalog.Msg
    | CategoryChosen String
    | ToggleFavorite Int
    | AddToCart Int
    | SetQuantity Int Int
    | RemoveFromCart Int
    | Checkout
    | AuthMsg Auth.Msg
    | Logout
    | NextSlide
    | PrevSlide
    | SelectSlide Int
    | ToggleNav
    | ToggleSide
    | ToggleDropdown String
    | OpenImage String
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
    ( { key = key
      , url = url
      , route = Route.fromUrl url
      , products = Loading
      , session = Session.decode flags
      , catalog = Catalog.init
      , auth = Auth.init
      , slide = 0
      , dropdown = Nothing
      , navOpen = False
      , sideOpen = False
      , lightbox = Nothing
      , orderPlaced = False
      }
    , Api.getProducts GotProducts
    )

slideCount : Int
slideCount =
    List.length Slide.all

slideInterval : Float
slideInterval =
    6000

subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch
        [ Time.every slideInterval (\_ -> NextSlide)
        , Browser.Events.onKeyDown escapeDecoder
        ]

escapeDecoder : Decode.Decoder Msg
escapeDecoder =
    Decode.field "key" Decode.string
        |> Decode.andThen
            (\key ->
                if key == "Escape" then
                    Decode.succeed CloseOverlays

                else
                    Decode.fail "ignored"
            )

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
            ( { model
                | url = url
                , route = Route.fromUrl url
                , catalog = Catalog.resetPage model.catalog
                , dropdown = Nothing
                , navOpen = False
                , sideOpen = False
                , lightbox = Nothing
                , orderPlaced = False
              }
            , Task.attempt (\_ -> NoOp) (Dom.setViewportOf contentId 0 0)
            )

        GotProducts result ->
            ( { model | products = Remote.fromResult result }, Cmd.none )

        Retry ->
            ( { model | products = Loading }, Api.getProducts GotProducts )

        CatalogMsg subMsg ->
            let
                ( catalog, cmd ) =
                    Catalog.update subMsg model.catalog
            in
            ( { model | catalog = catalog }, Cmd.map CatalogMsg cmd )

        CategoryChosen value ->
            ( model
            , Nav.pushUrl model.key
                (Route.href
                    (Route.Catalog
                        (if String.isEmpty value then
                            Nothing

                         else
                            Just value
                        )
                    )
                )
            )

        ToggleFavorite id ->
            updateSession (Session.toggleFavorite id) model

        AddToCart id ->
            updateSession (Session.addToCart id) model

        SetQuantity id quantity ->
            updateSession (Session.setQuantity id quantity) model

        RemoveFromCart id ->
            updateSession (Session.removeFromCart id) model

        Checkout ->
            updateSession Session.clearCart { model | orderPlaced = True }

        AuthMsg subMsg ->
            let
                ( auth, maybeUser ) =
                    Auth.update subMsg model.auth
            in
            case maybeUser of
                Just user ->
                    updateSession (Session.login user) { model | auth = auth }

                Nothing ->
                    ( { model | auth = auth }, Cmd.none )

        Logout ->
            updateSession Session.logout model

        NextSlide ->
            ( { model | slide = modBy slideCount (model.slide + 1) }, Cmd.none )

        PrevSlide ->
            ( { model | slide = modBy slideCount (model.slide - 1) }, Cmd.none )

        SelectSlide index ->
            ( { model | slide = index }, Cmd.none )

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

        CloseOverlays ->
            let
                ( auth, _ ) =
                    Auth.update Auth.Close model.auth
            in
            ( { model | lightbox = Nothing, dropdown = Nothing, navOpen = False, sideOpen = False, auth = auth }
            , Cmd.none
            )

updateSession : (Session -> Session) -> Model -> ( Model, Cmd Msg )
updateSession change model =
    let
        session =
            change model.session
    in
    ( { model | session = session }, Ports.saveSession (Session.encode session) )

contentId : String
contentId =
    "content"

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
        , account = Auth.view { toMsg = AuthMsg, onLogout = Logout } model.session.user model.auth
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
    case products of
        Loaded all ->
            all
                |> List.filter (\product -> product.id == id)
                |> List.head
                |> Maybe.map .name

        _ ->
            Nothing

viewPage : Model -> Html Msg
viewPage model =
    case model.route of
        Route.Home ->
            Home.view { onFavorite = ToggleFavorite, onAddToCart = AddToCart, onRetry = Retry } model.session model.products

        Route.About ->
            About.view

        Route.Catalog category ->
            Catalog.view
                { toMsg = CatalogMsg
                , onCategory = CategoryChosen
                , onFavorite = ToggleFavorite
                , onAddToCart = AddToCart
                , onRetry = Retry
                }
                model.session
                model.products
                category
                model.catalog

        Route.Product id ->
            viewProduct model id

        Route.Gallery ->
            Gallery.view { onOpenImage = OpenImage, onRetry = Retry } model.products

        Route.Favorites ->
            Favorites.view { onFavorite = ToggleFavorite, onAddToCart = AddToCart, onRetry = Retry } model.session model.products

        Route.Cart ->
            Cart.view
                { onQuantity = SetQuantity
                , onRemove = RemoveFromCart
                , onCheckout = Checkout
                , onRetry = Retry
                , orderPlaced = model.orderPlaced
                }
                model.session
                model.products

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

        Loaded all ->
            case List.filter (\product -> product.id == id) all |> List.head of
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
