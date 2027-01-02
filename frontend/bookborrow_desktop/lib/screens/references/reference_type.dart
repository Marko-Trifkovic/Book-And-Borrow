import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ReferenceField<T> {
  final String name;
  final String label;
  final String requiredMessage;
  final int maxLength;
  final String Function(T item) valueOf;

  const ReferenceField({
    required this.name,
    required this.label,
    required this.requiredMessage,
    required this.valueOf,
    this.maxLength = 100,
  });
}

/// Opis jednog šifarnika; ekran i forma su isti za svih pet.
class ReferenceType<T> {
  final String itemLabel;
  final BaseProvider<T> Function(BuildContext context) provider;
  final (int, String) Function(T item) itemOf;
  final List<ReferenceField<T>> fields;

  /// Samo gradovi imaju državu.
  final (int, String) Function(T item)? countryOf;

  const ReferenceType({
    required this.itemLabel,
    required this.provider,
    required this.itemOf,
    required this.fields,
    this.countryOf,
  });
}

final ReferenceType<Country> countryType = ReferenceType<Country>(
  itemLabel: 'Država',
  provider: (BuildContext context) => context.read<CountryProvider>(),
  itemOf: (Country country) => (country.id, country.name),
  fields: [
    ReferenceField<Country>(
      name: 'name',
      label: 'Naziv',
      requiredMessage: 'Naziv države je obavezan.',
      valueOf: (Country country) => country.name,
    ),
  ],
);

final ReferenceType<City> cityType = ReferenceType<City>(
  itemLabel: 'Grad',
  provider: (BuildContext context) => context.read<CityProvider>(),
  itemOf: (City city) => (city.id, city.name),
  countryOf: (City city) => (city.countryId, city.countryName),
  fields: [
    ReferenceField<City>(
      name: 'name',
      label: 'Naziv',
      requiredMessage: 'Naziv grada je obavezan.',
      valueOf: (City city) => city.name,
    ),
  ],
);

final ReferenceType<BookCategory> categoryType = ReferenceType<BookCategory>(
  itemLabel: 'Kategorija',
  provider: (BuildContext context) => context.read<CategoryProvider>(),
  itemOf: (BookCategory category) => (category.id, category.name),
  fields: [
    ReferenceField<BookCategory>(
      name: 'name',
      label: 'Naziv',
      requiredMessage: 'Naziv kategorije je obavezan.',
      valueOf: (BookCategory category) => category.name,
    ),
  ],
);

final ReferenceType<Author> authorType = ReferenceType<Author>(
  itemLabel: 'Autor',
  provider: (BuildContext context) => context.read<AuthorProvider>(),
  itemOf: (Author author) => (author.id, '${author.firstName} ${author.lastName}'),
  fields: [
    ReferenceField<Author>(
      name: 'firstName',
      label: 'Ime',
      requiredMessage: 'Ime autora je obavezno.',
      valueOf: (Author author) => author.firstName,
    ),
    ReferenceField<Author>(
      name: 'lastName',
      label: 'Prezime',
      requiredMessage: 'Prezime autora je obavezno.',
      valueOf: (Author author) => author.lastName,
    ),
  ],
);

final ReferenceType<Publisher> publisherType = ReferenceType<Publisher>(
  itemLabel: 'Izdavač',
  provider: (BuildContext context) => context.read<PublisherProvider>(),
  itemOf: (Publisher publisher) => (publisher.id, publisher.name),
  fields: [
    ReferenceField<Publisher>(
      name: 'name',
      label: 'Naziv',
      requiredMessage: 'Naziv izdavača je obavezan.',
      maxLength: 150,
      valueOf: (Publisher publisher) => publisher.name,
    ),
  ],
);
