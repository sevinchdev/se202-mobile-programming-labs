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