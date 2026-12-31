# Supplier Guard

A portfolio project. Fake data, not used by any company.

Scammers email a company and say a supplier has a "new bank account". They ask for the next payment to go there. I built a workflow that makes this hard. A second person must confirm the change by calling the supplier, using the phone number from the supplier file.

## How it works

1. Purchasing submits a bank account change in WEBCON. The system rejects a bad IBAN checksum. It also shows warnings, for example if the account belongs to another supplier or the phone number changed recently.
2. Accounting verifies the request. The person who submitted it cannot approve it.
3. Someone calls the supplier on the number from the supplier file, never the number in the email. This must be a different person from the verifier.
4. If the call confirms it, the new account is saved to the database and the old one is deactivated.

![WEBCON workflow diagram](zrzuty/17_webcon_schemat_obiegu.png)

The workflow in WEBCON.

## Tests

Tests were run in the WEBCON portal with three test accounts: a buyer and two accountants. Supplier calls were simulated. Details and screenshots are in [tests.md](tests.md).

## What's here

- `sql/`: the database scripts. `03_tests.sql` runs automatic checks and rolls back its changes.
- `bpmn/`: two process diagrams (BPMN 2.0).
- `zrzuty/`: WEBCON screenshots.
- `tests.md`: test results, with screenshots.

The diagrams and the app are in Polish.

## Running the SQL

1. Open `sql/01_lab_mdm.sql` in SQL Server Management Studio and run it with F5.
2. Then run `sql/02_zmiana_bez_wniosku.sql`. It creates a view that lists accounts changed outside the workflow.
3. Optional: run `sql/03_tests.sql`. It checks the IBAN function, the one-active-account rule and the view. All changes are rolled back. Expected result: 6 rows with PASS.

## Diagrams

Today:

![Today](bpmn/01_jak_jest_dzis.png)

With the app:

![With the app](bpmn/02_jak_dziala_z_aplikacja.png)

## Screenshots

Bad IBAN blocked on submit:

![Bad IBAN](zrzuty/05_webcon_blad_iban.png)

Warnings for accounting:

![Warnings](zrzuty/06_webcon_ostrzezenia.png)

The call must be made by a different person from the verifier:

![Separation of duties](zrzuty/07_webcon_rozdzial_obowiazkow.png)

Confirmed path: an automation runs a SQL procedure that saves the new account:

![Confirmed automation](zrzuty/08_webcon_automatyzacja_potwierdzone.png)

Accounting callback:

![Callback](zrzuty/04_webcon_callback.png)
