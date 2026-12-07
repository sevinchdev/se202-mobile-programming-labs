# Lab 12 - Fetch, Remember, Store

## Part 1 - Setup

**Run peek.dart twice. Are the three people the same? Remove seed and run it twice more.
What changed, and why does a seed matter for paging and for tests?**

With the seed lab12, both runs returned the same three people (Douglas, Ibralina and
ایلیا). Without a seed, every run returned different people, and the info object showed a
seed that the server made up. A seed matters for paging because page 2 only continues
page 1 if both come from the same seed; without one, every request is a new random set
and "page 2" means nothing. It matters for tests because a seeded request is
repeatable, so a test gets the same data every time.

**In people.json, find an object nested two levels deep, a number that is sent as a
string, and a value you could use as a unique id for a person.**

- Nested two levels deep: location.coordinates (also location.street), an object inside
  location, which is inside a person.
- A number sent as a string: location.coordinates.latitude and longitude, for example
  "-69.8246" (it is in quotes).
- A unique id: login.uuid. The API has no numeric id, and id.value can even be null.

**Request results=20 with nat=us,gb,nl and print the runtimeType of every postcode.
Which types do you see?**

Both String and int. US postcodes came as int (for example 42973), and GB and NL
postcodes came as String (for example "EH5 2SL" and "7032 UG"). So I cannot cast with
as int or as String, because one of them would crash for some country. The model uses
toString(), which accepts both.

**Add gender=female to the seeded request. Is the filter respected together with a
seed? Record what you saw.**

No, the filter was not respected. With seed=lab12 and gender=female I got a mix of male
and female people, and the first three were the same people as without the filter. The
seed decided the list and the gender filter was ignored. Both runs gave the same ten
people. The nat filter did work together with a seed (in the postcode experiment every
person was from us, gb or nl), so the app can filter by nationality but should not rely
on gender together with a seed.

**Look at info. There is no total. What does that mean for a Load more button?**

info only contains seed, results, page and version. The server never says how many
people exist, so the app cannot tell when it has reached the last page. A Load more
button can only ask for the next page; it cannot hide itself when everything is loaded,
as in Lab 11. The state has to carry the seed and the page number instead of a total.

## Part 2: Models and API service

**Q1. latitude arrives as "-69.8246". What happens with `as double`? What is the right call?**
`as double` does not convert. It only asserts the type, and a `String` is not a `double`, so it throws a `TypeError` at runtime. The right call is to convert explicitly: `double.parse(value.toString())`. `toString()` first makes it work whether the API sends a string or a number.

**Q2. Why is ignoring every key you do not need the right default?**
- **Security and privacy:** the response contains `login.password` and hashes. If the model never reads them, they are never held in memory, logged, or written to the database in Part 5.
- **Robustness:** if the API adds, renames or removes a field we do not use, our app keeps working.
- **Simplicity:** less code to write, test and maintain.
The principle is to take only the data you need.

## Part 3: Cubit for the people list

**Q1. Retry keeps the seed and pull to refresh changes it. Why is each right?**
The seed is the identity of a list. Retry means "the last attempt failed, try the same thing again". The same seed gives the same list, so the user gets what they were trying to load. Refresh means "show me something new", so a new seed (the current time in milliseconds) gives a different list. Same intent means the same seed. New intent means a new seed.

**Q2. Lab 11 needed a second request for details and this lab does not. What explains it?**
In Lab 11 the DummyJSON list returned a shorter version of each item, so full details needed a second request by id. In this lab the randomuser.me list already returns the full record of every person (name, location, dob, picture, and more). The details screen only needs the `Person` object that is already in memory, so we pass it through the constructor. This API also has no endpoint that returns one person by id, so a second request would not be possible anyway.


## Part 4
Q1. shared_preferences or not?

Theme: yes. One small bool, read at startup, no queries needed.
Login token: no. Prefs are plain text and unencrypted. Use secure storage (Keychain/Keystore).
500 favourite people: no. They are structured records that need sorting, searching and deleting one row at a time. That is a job for SQLite.
Last seed: yes. One small string that must survive a restart.

Q2. Misspelled key in one getter
The compiler does not complain, because a key is just a string. The getter reads a key that was never written, gets null and returns its default. The user sees a setting that is not remembered after a restart, with no error. Constants make a typo a compile error.

Q3. Stored file
Check on your device. On Android it is an XML file at /data/data/<package>/shared_prefs/FlutterSharedPreferences.xml. The keys are plain text with a flutter. prefix, such as flutter.dark_mode and flutter.page_size.

Q4. Uninstall and reinstall
Check on your device. The settings are gone: light theme, page size 20, no nationalities, and a new seed, so different people. Uninstalling deletes the app's private data.