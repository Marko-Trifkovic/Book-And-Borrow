using System.Reflection;
using BookBorrow.Model;
using BookBorrow.Model.Enums;
using BookBorrow.Services.LoanStateMachine;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services.Database;

public static class DatabaseSeeder
{
    public static async Task SeedAsync(BookBorrowDbContext database, decimal fineDailyAmount)
    {
        if (await database.Roles.AnyAsync())
            return;

        DateTime now = DateTime.UtcNow;
        Assembly seedAssembly = typeof(DatabaseSeeder).Assembly;
        byte[] ReadSeedImage(string fileName)
        {
            using Stream imageStream = seedAssembly.GetManifestResourceStream($"SeedImages.{fileName}")
                ?? throw new InvalidOperationException($"Seed slika {fileName} nije ugrađena u assembly.");
            using MemoryStream memoryStream = new MemoryStream();
            imageStream.CopyTo(memoryStream);

            return memoryStream.ToArray();
        }

        Country bosnia = new Country { Name = "Bosna i Hercegovina" };
        Country croatia = new Country { Name = "Hrvatska" };
        Country serbia = new Country { Name = "Srbija" };
        Dictionary<string, City> citiesByName = new[]
        {
            new City { Name = "Sarajevo", Country = bosnia },
            new City { Name = "Mostar", Country = bosnia },
            new City { Name = "Tuzla", Country = bosnia },
            new City { Name = "Banja Luka", Country = bosnia },
            new City { Name = "Zenica", Country = bosnia },
            new City { Name = "Zagreb", Country = croatia },
            new City { Name = "Split", Country = croatia },
            new City { Name = "Beograd", Country = serbia },
            new City { Name = "Novi Sad", Country = serbia },
        }.ToDictionary(city => city.Name);
        database.Cities.AddRange(citiesByName.Values);

        Role adminRole = new Role { Name = Roles.Admin };
        Role memberRole = new Role { Name = Roles.Member };
        database.Roles.AddRange(adminRole, memberRole);

        string testPasswordHash = BCrypt.Net.BCrypt.HashPassword("test");
        Dictionary<string, User> usersByUsername = new[]
        {
            ("desktop", "Selma", "Hadžić", "Sarajevo", "+387 61 111 222", adminRole),
            ("mobile", "Amar", "Begović", "Mostar", "+387 62 333 444", memberRole),
            ("tarik", "Tarik", "Mehić", "Sarajevo", "+387 61 555 666", memberRole),
            ("lana", "Lana", "Jukić", "Mostar", null, memberRole),
            ("adnan", "Adnan", "Softić", "Tuzla", "+387 63 777 888", memberRole),
            ("ivana", "Ivana", "Perić", "Zagreb", null, memberRole),
            ("dino", "Dino", "Bašić", "Zenica", "+387 61 999 000", memberRole),
            ("sara", "Sara", "Omerović", "Banja Luka", null, memberRole),
        }.Select((userData, userIndex) => new User
        {
            Username = userData.Item1,
            FirstName = userData.Item2,
            LastName = userData.Item3,
            Email = $"{userData.Item1}@example.com",
            City = citiesByName[userData.Item4],
            PhoneNumber = userData.Item5,
            PasswordHash = testPasswordHash,
            IsActive = true,
            CreatedAt = now.AddDays(-120 + userIndex * 5),
            UserRoles = [new UserRole { Role = userData.Item6 }],
        }).ToDictionary(user => user.Username);
        database.Users.AddRange(usersByUsername.Values);
        User librarian = usersByUsername["desktop"];

        Dictionary<string, Category> categoriesByName = new[] { "Klasici", "Roman", "Fantastika", "Naučna fantastika", "Krimi", "Istorija", "Popularna nauka", "Dječije knjige" }
            .Select(categoryName => new Category { Name = categoryName })
            .ToDictionary(category => category.Name);
        Dictionary<string, Author> authorsByLastName = new[]
        {
            ("Ivo", "Andrić"), ("Meša", "Selimović"), ("Branko", "Ćopić"), ("Fjodor M.", "Dostojevski"), ("Lav N.", "Tolstoj"),
            ("George", "Orwell"), ("J. R. R.", "Tolkien"), ("Agatha", "Christie"), ("Isaac", "Asimov"), ("Stephen", "Hawking"),
            ("Yuval Noah", "Harari"), ("Antoine de", "Saint-Exupéry"), ("Gabriel", "García Márquez"),
        }.Select(authorName => new Author { FirstName = authorName.Item1, LastName = authorName.Item2 })
            .ToDictionary(author => author.LastName);
        Dictionary<string, Publisher> publishersByName = new[] { "Svjetlost", "Buybook", "Laguna", "Vulkan", "Školska knjiga" }
            .Select(publisherName => new Publisher { Name = publisherName })
            .ToDictionary(publisher => publisher.Name);

        (string, string, string, string, int, string)[] bookList = new[]
        {
            ("Na Drini ćuprija", "Andrić", "Klasici", "Svjetlost", 1945, "Hronika višegradskog mosta i ljudi koji su kroz četiri stoljeća živjeli uz njega."),
            ("Prokleta avlija", "Andrić", "Klasici", "Svjetlost", 1954, "Priča o istanbulskom zatvoru i sudbinama zatvorenika, ispričana kroz sjećanja fra Petra."),
            ("Derviš i smrt", "Selimović", "Klasici", "Buybook", 1966, "Šejh Ahmed Nurudin preispituje vjeru, vlast i pravdu nakon hapšenja svog brata."),
            ("Tvrđava", "Selimović", "Klasici", "Buybook", 1970, "Ahmet Šabo se vraća iz rata i pokušava sačuvati ljudskost u svijetu straha i nepovjerenja."),
            ("Orlovi rano lete", "Ćopić", "Dječije knjige", "Školska knjiga", 1957, "Družina dječaka iz Lipova iz igre ulazi u ozbiljne događaje rata."),
            ("Bašta sljezove boje", "Ćopić", "Roman", "Svjetlost", 1970, "Topla i duhovita sjećanja na djetinjstvo, djeda Radu i ljude iz zavičaja."),
            ("Zločin i kazna", "Dostojevski", "Klasici", "Laguna", 1866, "Raskoljnikov počini ubistvo i potom se bori sa savješću i posljedicama."),
            ("Ana Karenjina", "Tolstoj", "Klasici", "Laguna", 1877, "Priča o ljubavi, braku i društvenim pravilima ruske aristokratije."),
            ("1984", "Orwell", "Naučna fantastika", "Vulkan", 1949, "Winston Smith živi u totalitarnoj državi u kojoj Veliki Brat nadzire svaki korak."),
            ("Životinjska farma", "Orwell", "Roman", "Vulkan", 1945, "Basna o životinjama koje preuzmu farmu, a revolucija se pretvori u novu tiraniju."),
            ("Hobit", "Tolkien", "Fantastika", "Laguna", 1937, "Bilbo Baggins kreće na neočekivano putovanje sa patuljcima i čarobnjakom Gandalfom."),
            ("Gospodar prstenova: Družina prstena", "Tolkien", "Fantastika", "Laguna", 1954, "Frodo dobija zadatak da uništi Jedinstveni prsten prije nego što ga Sauron povrati."),
            ("Ubistvo u Orijent ekspresu", "Christie", "Krimi", "Vulkan", 1934, "Herkul Poaro istražuje ubistvo u vozu zarobljenom u snijegu."),
            ("I onda nije bilo nikoga", "Christie", "Krimi", "Vulkan", 1939, "Deset stranaca na izolovanom ostrvu nestaje jedan po jedan."),
            ("Fondacija", "Asimov", "Naučna fantastika", "Laguna", 1951, "Hari Seldon predviđa pad Galaktičkog carstva i osniva Fondaciju da skrati mračno doba."),
            ("Ja, robot", "Asimov", "Naučna fantastika", "Laguna", 1950, "Priče o robotima i tri zakona robotike koji upravljaju njihovim ponašanjem."),
            ("Kratka povijest vremena", "Hawking", "Popularna nauka", "Školska knjiga", 1988, "Pristupačno objašnjenje svemira, crnih rupa i prirode vremena."),
            ("Sapiens", "Harari", "Istorija", "Buybook", 2011, "Kratka istorija čovječanstva od lovaca i sakupljača do moderne civilizacije."),
            ("Mali princ", "Saint-Exupéry", "Dječije knjige", "Školska knjiga", 1943, "Pilot u pustinji upoznaje malog princa sa daleke planete."),
            ("Sto godina samoće", "García Márquez", "Roman", "Laguna", 1967, "Sedam generacija porodice Buendía u izmišljenom gradu Macondu."),
        };

        int inventoryNumber = 0;
        Dictionary<string, Book> booksByTitle = bookList.Select((bookData, bookIndex) =>
        {
            Book book = new Book
            {
                Title = bookData.Item1,
                Authors = [authorsByLastName[bookData.Item2]],
                Category = categoriesByName[bookData.Item3],
                Publisher = publishersByName[bookData.Item4],
                PublicationYear = bookData.Item5,
                Description = bookData.Item6,
                CoverImage = ReadSeedImage($"cover-{bookIndex + 1:D2}.jpg"),
            };
            int copyCount = book.Title == "Mali princ" ? 1 : 3;
            for (int copyIndex = 0; copyIndex < copyCount; copyIndex++)
            {
                inventoryNumber++;
                book.Copies.Add(new BookCopy { InventoryCode = BookService.CreateInventoryCode(book.Title, inventoryNumber), Status = BookCopyStatus.Available });
            }

            return book;
        }).ToDictionary(book => book.Title);
        database.Books.AddRange(booksByTitle.Values);

        (string, string, LoanStatus, int, string?)[] loanList = new[]
        {
            ("mobile", "Na Drini ćuprija", LoanStatus.Completed, 90, (string?)null),
            ("mobile", "Hobit", LoanStatus.Completed, 70, null),
            ("mobile", "1984", LoanStatus.Completed, 50, null),
            ("tarik", "Derviš i smrt", LoanStatus.Completed, 85, null),
            ("tarik", "Hobit", LoanStatus.Completed, 40, null),
            ("lana", "Ana Karenjina", LoanStatus.Completed, 80, null),
            ("lana", "Mali princ", LoanStatus.Completed, 60, null),
            ("adnan", "Fondacija", LoanStatus.Completed, 75, null),
            ("ivana", "Sapiens", LoanStatus.Completed, 65, null),
            ("dino", "Ubistvo u Orijent ekspresu", LoanStatus.Completed, 55, null),
            ("mobile", "Mali princ", LoanStatus.Borrowed, 8, null),
            ("tarik", "Zločin i kazna", LoanStatus.Borrowed, 6, null),
            ("adnan", "Tvrđava", LoanStatus.Borrowed, 25, null),
            ("sara", "Hobit", LoanStatus.Borrowed, 4, null),
            ("ivana", "Fondacija", LoanStatus.Approved, 2, null),
            ("dino", "Sto godina samoće", LoanStatus.Approved, 1, null),
            ("mobile", "Sapiens", LoanStatus.Pending, 1, null),
            ("lana", "Ja, robot", LoanStatus.Pending, 0, null),
            ("sara", "Kratka povijest vremena", LoanStatus.Pending, 0, null),
            ("adnan", "Životinjska farma", LoanStatus.Rejected, 20, "Svi primjerci su trenutno na reviziji fonda."),
            ("tarik", "Prokleta avlija", LoanStatus.Cancelled, 15, null),
        };

        Dictionary<(string, string), (int DaysLate, bool IsPaid)> lateReturns = new()
        {
            [("mobile", "Hobit")] = (3, true),
            [("lana", "Ana Karenjina")] = (6, true),
            [("tarik", "Hobit")] = (4, false),
        };

        foreach ((string? username, string? bookTitle, LoanStatus finalStatus, int daysAgo, string? rejectionReason) in loanList.OrderByDescending(loanData => loanData.Item4))
        {
            User member = usersByUsername[username];
            Book book = booksByTitle[bookTitle];
            DateTime requestedAt = now.AddDays(-daysAgo).AddHours(-3);
            Loan loan = new Loan { User = member, Book = book, Status = finalStatus, RequestedAt = requestedAt };
            loan.StatusHistory.Add(new LoanStatusHistory { ToStatus = LoanStatus.Pending, ChangedByUser = member, ChangedAt = requestedAt });

            if (finalStatus == LoanStatus.Rejected)
            {
                loan.RejectionReason = rejectionReason;
                loan.StatusHistory.Add(new LoanStatusHistory { FromStatus = LoanStatus.Pending, ToStatus = LoanStatus.Rejected, ChangedByUser = librarian, ChangedAt = requestedAt.AddHours(5), Reason = rejectionReason });
            }
            else if (finalStatus == LoanStatus.Cancelled)
                loan.StatusHistory.Add(new LoanStatusHistory { FromStatus = LoanStatus.Pending, ToStatus = LoanStatus.Cancelled, ChangedByUser = member, ChangedAt = requestedAt.AddHours(2) });
            else if (finalStatus != LoanStatus.Pending)
            {
                BookCopy assignedCopy = finalStatus == LoanStatus.Completed
                    ? book.Copies.First()
                    : book.Copies.First(bookCopy => bookCopy.Status == BookCopyStatus.Available);
                loan.BookCopy = assignedCopy;
                loan.ApprovedAt = requestedAt.AddHours(4);
                loan.StatusHistory.Add(new LoanStatusHistory { FromStatus = LoanStatus.Pending, ToStatus = LoanStatus.Approved, ChangedByUser = librarian, ChangedAt = loan.ApprovedAt.Value });
                if (finalStatus == LoanStatus.Approved)
                {
                    assignedCopy.Status = BookCopyStatus.Reserved;
                    loan.PickupCode = PendingLoanState.NewPickupCode();
                }
                else if (finalStatus == LoanStatus.Borrowed)
                    assignedCopy.Status = BookCopyStatus.Borrowed;

                if (finalStatus is LoanStatus.Borrowed or LoanStatus.Completed)
                {
                    loan.BorrowedAt = requestedAt.AddDays(1);
                    loan.DueDate = loan.BorrowedAt.Value.AddDays(14);
                    loan.StatusHistory.Add(new LoanStatusHistory { FromStatus = LoanStatus.Approved, ToStatus = LoanStatus.Borrowed, ChangedByUser = librarian, ChangedAt = loan.BorrowedAt.Value });
                }

                if (finalStatus == LoanStatus.Completed)
                {
                    (int daysLate, bool isPaid) = lateReturns.GetValueOrDefault((username, bookTitle));
                    loan.ReturnedAt = loan.BorrowedAt!.Value.AddDays(daysLate > 0 ? 14 + daysLate : 10);
                    loan.StatusHistory.Add(new LoanStatusHistory { FromStatus = LoanStatus.Borrowed, ToStatus = LoanStatus.Completed, ChangedByUser = librarian, ChangedAt = loan.ReturnedAt.Value });
                    loan.Fine = FineService.CreateForReturn(loan, fineDailyAmount);
                    if (loan.Fine != null && isPaid)
                        loan.Fine.PaidAt = loan.ReturnedAt.Value.AddDays(1);
                }
            }

            database.Loans.Add(loan);
        }

        database.Reservations.AddRange(
            new Reservation { User = usersByUsername["tarik"], Book = booksByTitle["Mali princ"], Status = ReservationStatus.Waiting, CreatedAt = now.AddDays(-5) },
            new Reservation { User = usersByUsername["sara"], Book = booksByTitle["Mali princ"], Status = ReservationStatus.Waiting, CreatedAt = now.AddDays(-3) });

        (string, string, int, string?)[] reviewList = new[]
        {
            ("mobile", "Na Drini ćuprija", 5, "Remek-djelo, most kao svjedok istorije."),
            ("mobile", "Hobit", 4, "Lijepa avantura, idealna za opuštanje."),
            ("mobile", "1984", 5, "Zastrašujuće aktuelno i danas."),
            ("tarik", "Derviš i smrt", 5, "Svaka rečenica je za citiranje."),
            ("tarik", "Hobit", 4, (string?)null),
            ("lana", "Ana Karenjina", 4, "Dugačka, ali vrijedi svake stranice."),
            ("lana", "Mali princ", 5, "Za djecu i za odrasle."),
            ("adnan", "Fondacija", 4, "Odlična ideja, malo suhoparan stil."),
            ("ivana", "Sapiens", 3, "Zanimljivo, ali mjestimično pojednostavljeno."),
            ("dino", "Ubistvo u Orijent ekspresu", 5, "Kraj nisam očekivao."),
        };
        database.Reviews.AddRange(reviewList.Select((reviewData, reviewIndex) => new Review
        {
            User = usersByUsername[reviewData.Item1],
            Book = booksByTitle[reviewData.Item2],
            Rating = reviewData.Item3,
            Comment = reviewData.Item4,
            CreatedAt = now.AddDays(-30 + reviewIndex),
        }));

        database.WishlistItems.AddRange(
            new WishlistItem { User = usersByUsername["mobile"], Book = booksByTitle["Gospodar prstenova: Družina prstena"], AddedAt = now.AddDays(-12) },
            new WishlistItem { User = usersByUsername["mobile"], Book = booksByTitle["Fondacija"], AddedAt = now.AddDays(-9) },
            new WishlistItem { User = usersByUsername["mobile"], Book = booksByTitle["Sto godina samoće"], AddedAt = now.AddDays(-2) },
            new WishlistItem { User = usersByUsername["lana"], Book = booksByTitle["Tvrđava"], AddedAt = now.AddDays(-7) },
            new WishlistItem { User = usersByUsername["dino"], Book = booksByTitle["Hobit"], AddedAt = now.AddDays(-4) });

        database.Notifications.AddRange(
            new Notification { User = usersByUsername["mobile"], Title = "Knjiga preuzeta", Body = "Posudili ste knjigu \"Mali princ\". Rok za povrat je 14 dana.", IsRead = true, CreatedAt = now.AddDays(-7) },
            new Notification { User = usersByUsername["mobile"], Title = "Zahtjev zaprimljen", Body = "Vaš zahtjev za knjigu \"Sapiens\" čeka odobrenje.", IsRead = false, CreatedAt = now.AddDays(-1) },
            new Notification { User = usersByUsername["ivana"], Title = "Zahtjev odobren", Body = "Knjiga \"Fondacija\" vas čeka u biblioteci.", IsRead = false, CreatedAt = now.AddDays(-2) },
            new Notification { User = usersByUsername["adnan"], Title = "Zahtjev odbijen", Body = "Zahtjev za knjigu \"Životinjska farma\" je odbijen: Svi primjerci su trenutno na reviziji fonda.", IsRead = true, CreatedAt = now.AddDays(-20) },
            new Notification { User = usersByUsername["adnan"], Title = "Rok za povrat je istekao", Body = "Rok za povrat knjige \"Tvrđava\" je istekao. Molimo vratite knjigu.", IsRead = false, CreatedAt = now.AddDays(-1) },
            new Notification { User = usersByUsername["tarik"], Title = "Rezervacija zaprimljena", Body = "Nalazite se u redu čekanja za knjigu \"Mali princ\".", IsRead = false, CreatedAt = now.AddDays(-5) });

        database.News.AddRange(
            new News { Title = "Nove knjige u fondu", Body = "U fond su stigli novi naslovi iz oblasti fantastike i popularne nauke. Pogledajte katalog i pošaljite zahtjev za posudbu.", Image = ReadSeedImage("news-1.jpg"), PublishedAt = now.AddDays(-20), AuthorUser = librarian },
            new News { Title = "Produženo radno vrijeme", Body = "Tokom ispitnog roka biblioteka radi od 8 do 21 sat, radnim danima i subotom.", Image = ReadSeedImage("news-2.jpg"), PublishedAt = now.AddDays(-14), AuthorUser = librarian },
            new News { Title = "Književno veče", Body = "Pozivamo vas na književno veče posvećeno djelima Meše Selimovića, u petak u 19 sati u čitaonici.", Image = ReadSeedImage("news-3.jpg"), PublishedAt = now.AddDays(-6), AuthorUser = librarian },
            new News { Title = "Mobilna aplikacija", Body = "Zahtjeve za posudbu, rezervacije i listu želja sada možete voditi iz mobilne aplikacije.", Image = ReadSeedImage("news-4.jpg"), PublishedAt = now.AddDays(-1), AuthorUser = librarian });

        ChatSession chatSession = new ChatSession { User = usersByUsername["mobile"], Title = "Preporuka za fantastiku", CreatedAt = now.AddDays(-3) };
        chatSession.Messages.Add(new ChatMessage { Role = ChatMessageRole.User, Content = "Pročitao sam Hobita. Šta da čitam dalje?", CreatedAt = now.AddDays(-3) });
        chatSession.Messages.Add(new ChatMessage { Role = ChatMessageRole.Assistant, Content = "Ako vam se dopao Hobit, prirodan nastavak je \"Gospodar prstenova: Družina prstena\". Dostupna su tri primjerka.", CreatedAt = now.AddDays(-3).AddSeconds(5) });
        database.ChatSessions.Add(chatSession);

        await database.SaveChangesAsync();
    }
}
