<p align="center"><img src="pryklady/kartky.png" width="680" alt="Дві картки для Apple Wallet: зелений дуб Андрійко з кодом на GitHub і рожевий з кодом на LinkedIn"></p>

# Картка з Андрійком

Візитівка, що живе в Apple Wallet. На ній твоє ім'я, малюнок і QR-код із посиланням: хтось наводить камеру й відкриває твою сторінку.

**[Зробити свою картку](https://rxvkbr.github.io/andriiko-wallet/)** · [English](#english)

## Як зробити свою

1. **Намалюй картку.** Відкрий сторінку за посиланням вище або файл `index.html` із цього проєкту. Впиши ім'я, назву й посилання, вибери Андрійка або свій малюнок і натисни **Завантажити картку**.
2. **Завантаж проєкт на Mac.** Угорі **Code**, далі **Download ZIP**, і розпакуй.
3. **Запусти скрипт.** У Терміналі набери `bash ` з пробілом у кінці, перетягни у вікно файл `pidpysaty.sh` і натисни Enter.
4. **Візьми сертифікат.** Перший раз скрипт відкриє сторінку Apple і підкаже кроки. Потім запусти його ще раз.
5. **Додай на iPhone.** Готовий файл `.pkpass` лежить у теці `kartky`. Передай його через AirDrop і натисни **Додати**.

Далі для кожної нової картки потрібні лише кроки 1, 3 і 5.

## Що потрібно

- Mac і платний акаунт Apple Developer. Без підпису Apple не приймає картку з власним малюнком.
- iPhone. Малюнок на всю картку показує iOS 27, на старіших версіях буде смуга з малюнком угорі.

**Без акаунта розробника** теж можна. В iOS 27 відкрий Wallet, торкни **+**, **Create a Pass**, **Create Pass Manually**, далі **Add Code** і наведи камеру на код зі сторінки. Вийде картка без малюнка.

## Про безпеку

- Сторінка працює у твоєму браузері й нічого нікуди не надсилає.
- Скрипт створює ключ на твоєму Mac, у теці `~/.andriiko-wallet`. Нікому його не передавай. Єдине, що скрипт бере з мережі, це відкритий сертифікат Apple.
- Ключі, сертифікати й готові картки занесено в `.gitignore`, тож у твою копію проєкту вони випадково не потраплять.
- Усередині файлу `.pkpass` лишається ім'я, на яке оформлено акаунт розробника. На картці його не видно, але той, кому ти надішлеш сам файл, може його знайти. Коли показуєш лише код на екрані, його не бачить ніхто.

## Що де лежить

| Місце | Що там |
|---|---|
| [`index.html`](index.html) | Сторінка, на якій роблять картку |
| [`pidpysaty.sh`](pidpysaty.sh) | Скрипт, який підписує картки на Mac |
| [`kartky/`](kartky/) | Сюди лягають твої картки |
| [`maliunky/`](maliunky/) | Зелений і рожевий Андрійко |
| [`pryklady/`](pryklady/) | Дві картки, з яких усе почалося |

## Умови

Код вільний ([MIT](LICENSE)). Андрійка можна брати на свою картку: назви автора, не продавай і ділися на тих самих умовах ([CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.uk)).

Персонаж і світ: Andrew Amand, [Андрійко Чаклун](https://github.com/rxvkbr/andriiko-chaklun). Зроблено разом із Claude.

## English

A business card that lives in Apple Wallet, with your name, a picture and a QR code that opens your link.

1. **Design it.** Open the [card page](https://rxvkbr.github.io/andriiko-wallet/) or `index.html` from this project, fill in your name, title and link, pick Andriiko or your own picture, and press **Download the card**.
2. **Get the project onto your Mac:** **Code**, then **Download ZIP**, and unpack it.
3. **Run the script.** In Terminal type `bash ` with a space at the end, drag `pidpysaty.sh` into the window and press Enter.
4. **Get a certificate.** The first time, the script opens Apple's page and lists the steps. Then run it again.
5. **Add it.** The finished `.pkpass` file is in `kartky`. Send it to your iPhone with AirDrop and tap **Add**.

You need a Mac and a paid Apple Developer account, because Apple only accepts cards with custom artwork when they are signed. Without an account, iOS 27 can make a card without the picture: in Wallet tap **+**, **Create a Pass**, **Create Pass Manually**, then **Add Code**, and scan the code on the page.

The page sends nothing anywhere, and your private key stays on your Mac in `~/.andriiko-wallet`. The `.pkpass` file does contain the name on your developer account. It isn't shown on the card, but anyone you send the file to can find it.

Code: [MIT](LICENSE). Andriiko: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/), by Andrew Amand.
