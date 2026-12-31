# Store Products

BIM 493 - Mobile Programming I, 4th Assignment.
A Flutter app for finding store products by barcode and managing them.

## Features

- Search by barcode; an unknown barcode offers to add a new product
- Add, edit and delete products (deleting asks for confirmation)
- Price is calculated from the unit price and tax rate
- Validation: required fields, duplicate barcodes, negative stock
- Data is stored locally with sqflite and survives restarts
- Card grid that adapts to the screen width

## Run

    flutter pub get
    flutter run

## Test

    flutter test

End-to-end runs against the real database (the second one checks that the
data of the first one survived a restart):

    flutter test integration_test/first_run_test.dart -d windows
    flutter test integration_test/second_run_test.dart -d windows

GitHub Actions repeats them on an Android emulator and builds the APK.

## Structure

- `lib/models` - the Product model
- `lib/data` - database setup and repository (all SQL)
- `lib/providers` - state management with Provider
- `lib/screens`, `lib/widgets` - user interface
- `lib/utils` - form validation
