# Сувенірна крамниця

Персональний проєкт, тема 3: сувенірна крамниця.

Односторінковий сайт на Elm. Є каталог з пошуком, фільтром за категоріями, сортуванням і пагінацією, сторінка товару, галерея, обране, кошик з оформленням замовлення і сторінка контактів з картою. Увійти можна через Google.

Товари лежать у `public/data/products.json`. Обране, кошик і замовлення зберігаються в localStorage.

## Стек

Elm 0.19, Vite, SCSS і Bootstrap 5, Leaflet для карти, Firebase Auth для входу. Код перевіряється ESLint, elm-format і elm-review.

## Запуск

Потрібен Node.js 18 або новіший.

```bash
npm install
npm run dev
```

Інші команди:

- `npm run build` збирає проєкт у `dist/`
- `npm run preview` запускає зібрану версію
- `npm run lint` запускає всі перевірки коду
- `npm run format` форматує Elm-файли

## Вхід через Google

Сайт працює і без цього, просто кнопка входу скаже, що вхід не налаштований. Щоб увімкнути:

1. Створити проєкт у [Firebase Console](https://console.firebase.google.com/) і додати до нього Web app.
2. В Authentication → Sign-in method увімкнути Google.
3. Скопіювати `.env.example` в `.env` і вписати значення з Project settings.
4. Якщо сайт розгортається не на localhost, додати домен в Authentication → Settings → Authorized domains.

## Структура

```
src/
  Main.elm            головний модуль: стан, повідомлення, update, view
  Route.elm           маршрути і хлібні крихти
  Api.elm             запит до products.json
  Ports.elm           порти для зв'язку з JS
  Data/               типи, декодери, логіка каталогу
  Component/          хедер, слайдер, меню, картка товару, пагінація та інше
  Page/               сторінки
  styles/             SCSS
  main.js             запуск Elm і підключення JS-частин
  auth.js             Firebase Auth
  leaflet-map.js      елемент <leaflet-map> для карти
  image-fallback.js   заглушка для зображень, які не завантажились
  storage.js          читання і запис localStorage
```
