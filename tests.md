# Tests

Tests were run in the WEBCON portal with three test accounts: a buyer and two accountants. Supplier calls were simulated.

## Main checks

### 1. Wrong IBAN

- **Tried:** a new request with an IBAN that has a wrong checksum.

![Wrong IBAN](zrzuty/05_webcon_blad_iban.png)

### 2. Another supplier's account, and a recently changed phone

- **Tried:** a new request with an account that already belongs to another supplier, for a supplier whose phone changed in the last 30 days.

![Warnings](zrzuty/06_webcon_ostrzezenia.png)

### 3. Author approves their own request

- **Tried:** the accountant who wrote a request tried to approve it.

![Author refused](zrzuty/09_webcon_autor_nie_zatwierdzi.png)

### 4. Same person verifies and confirms the call

- **Tried:** the accountant who verified the request also confirmed the call.

![Separation of duties](zrzuty/07_webcon_rozdzial_obowiazkow.png)

### 5. Direct change in SQL

- **Tried:** the active IBAN of a supplier was changed directly in SQL, without a request.
- The view `dbo.v_ZmianaBezWniosku` shows the change. It is detected, not blocked.

![SQL change](zrzuty/18_sql_zmiana_bez_wniosku.png)

## More checks

- **Confirmed path:** the call-back result "Potwierdził" leads to "Zmieniony". The automation saves the new account.

![Callback](zrzuty/04_webcon_callback.png)

![Confirmed automation](zrzuty/08_webcon_automatyzacja_potwierdzone.png)

- **Admin edit on a finished request:** the change went through, and the history shows the admin. Detected, not blocked.
- **Payment hold:** the change is dated 31 Dec 2026 and the hold is until 7 Jan 2027. The date is stored only.

![Payment hold](zrzuty/10_webcon_zmieniony_z_blokada.png)

- **Fake email with a new number:** the call check stopped it, and the requests were rejected.
- **Two requests, second back to the old IBAN:** warning "rachunek zmieniano w ostatnich 30 dniach".
- **Foreign IBAN (DE89...):** went to verification, then to call-back.
- **Second accountant changes the IBAN during call-back:** no change.
- **Going around the call-back:** the only route to "Zmieniony" is "Potwierdzone" after call-back.
