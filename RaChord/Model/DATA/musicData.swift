import Foundation
import SwiftData
import SwiftUI

enum Genres: String, CaseIterable, Codable {
    case rap = "Rap"
    case pop = "Pop"
    case rock = "Rock"
    case rnb = "R&B"
    case soul = "Soul"
    case jazz = "Jazz"
    case blues = "Blues"
    case electro = "Electro"
    case reggae = "Reggae"
    case latin = "Latino"
    case classical = "Classique"
    case country = "Country"
    case folk = "Folk"
    case metal = "Metal"
    case funk = "Funk"
}


enum Mood: String, CaseIterable, Codable {
    case happy = "Joie"
    case neutral = "Neutre"
    case sad = "Triste"
    case angry = "En colère"
}

enum Moment: String, CaseIterable, Codable {
    case morning = "Matin"
    case afternoon = "Journée"
    case evening = "Soirée"
}

enum Energy: String, CaseIterable, Codable {
    case veryLow = "Calme"
    case low = "Douce"
    case moderate = "Equilibrée"
    case high = "Energique"
    case veryHigh = "Intense"
}

enum Curiosity: String, CaseIterable, Codable {
    case safety = "Valeur sûre"
    case suprise = "Surprends-moi"
}


@Model
class Artist {
    var nameArist: String
    var photoArtist: String

    init(nameArist: String, photoArtist: String) {
        self.nameArist = nameArist
        self.photoArtist = photoArtist
    }
}

@Model
class Music {
    var titre: String
    var artist: [Artist]
    var album: String
    var genre: [Genres]
    var mood: [Mood]
    var moment: [Moment]
    var energie: [Energy]
    var image: String
    var previewUrl: String? = nil
    var trackViewUrl: String? = nil
    var trackId: Int? = nil

    @Relationship(inverse: \LibraryModel.music)
    var libraryEntries: [LibraryModel] = []
    
    
    init(titre: String, artist: [Artist], album: String, genre: [Genres], mood: [Mood], moment: [Moment], energie: [Energy], image: String) {
        self.titre = titre
        self.artist = artist
        self.album = album
        self.genre = genre
        self.mood = mood
        self.moment = moment
        self.energie = energie
        self.image = image
    }

    
}

@Model
class profil {
    var firstName: String
    var lastName: String
    var pseudo: String
    var preftypes: [Genres]
    var photo: String
    var prefArtists: [Artist]

    init(firstName: String, lastName: String, pseudo: String, preftypes: [Genres], photo: String, prefArtists: [Artist]) {
        self.firstName = firstName
        self.lastName = lastName
        self.pseudo = pseudo
        self.preftypes = preftypes
        self.photo = photo
        self.prefArtists = prefArtists
    }
}

// Le CSV renseigne le titre, l’artiste, l’album et le genre.
func makeBaseMusics() -> [Music] {
    [
        Music(
            titre: "GOD'S PLAN",
            artist: [Artist(nameArist: "Drake", photoArtist: "")],
            album: "Scorpion",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZaNVXxAIYGMfsJqr4Jf2bz5WZygK1KGdHBMe1zjntOA&s=10"
        ),
        Music(
            titre: "HUMBLE.",
            artist: [Artist(nameArist: "Kendrick Lamar", photoArtist: "")],
            album: "DAMN.",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "SICKO MODE",
            artist: [Artist(nameArist: "Travis Scott", photoArtist: "")],
            album: "ASTROWORLD",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Not Like Us",
            artist: [Artist(nameArist: "Kendrick Lamar", photoArtist: "")],
            album: "Not Like Us",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Bande organisée",
            artist: [Artist(nameArist: "13 Organisé", photoArtist: "")],
            album: "13 Organisé",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Tout oublier",
            artist: [Artist(nameArist: "Angèle feat. Roméo Elvis", photoArtist: "")],
            album: "Brol",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Au DD",
            artist: [Artist(nameArist: "PNL", photoArtist: "")],
            album: "Deux frères",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Basique",
            artist: [Artist(nameArist: "Orelsan", photoArtist: "")],
            album: "La fête est finie",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "INDUSTRY BABY",
            artist: [Artist(nameArist: "Lil Nas X & Jack Harlow", photoArtist: "")],
            album: "MONTERO",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "FE!N",
            artist: [Artist(nameArist: "Travis Scott feat. Playboi Carti", photoArtist: "")],
            album: "UTOPIA",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Blinding Lights",
            artist: [Artist(nameArist: "The Weeknd", photoArtist: "")],
            album: "After Hours",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Shape of You",
            artist: [Artist(nameArist: "Ed Sheeran", photoArtist: "")],
            album: "÷ (Divide)",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Levitating",
            artist: [Artist(nameArist: "Dua Lipa", photoArtist: "")],
            album: "Future Nostalgia",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Flowers",
            artist: [Artist(nameArist: "Miley Cyrus", photoArtist: "")],
            album: "Endless Summer Vacation",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "As It Was",
            artist: [Artist(nameArist: "Harry Styles", photoArtist: "")],
            album: "Harry's House",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Espresso",
            artist: [Artist(nameArist: "Sabrina Carpenter", photoArtist: "")],
            album: "Short n' Sweet",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Anti-Hero",
            artist: [Artist(nameArist: "Taylor Swift", photoArtist: "")],
            album: "Midnights",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "bad guy",
            artist: [Artist(nameArist: "Billie Eilish", photoArtist: "")],
            album: "WHEN WE ALL FALL ASLEEP, WHERE DO WE GO?",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Birds of a Feather",
            artist: [Artist(nameArist: "Billie Eilish", photoArtist: "")],
            album: "HIT ME HARD AND SOFT",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Cruel Summer",
            artist: [Artist(nameArist: "Taylor Swift", photoArtist: "")],
            album: "Lover",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Djadja",
            artist: [Artist(nameArist: "Aya Nakamura", photoArtist: "")],
            album: "NAKAMURA",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Dernière danse",
            artist: [Artist(nameArist: "Indila", photoArtist: "")],
            album: "Mini World",
            genre: [.pop],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Heathens",
            artist: [Artist(nameArist: "Twenty One Pilots", photoArtist: "")],
            album: "Suicide Squad: The Album",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Believer",
            artist: [Artist(nameArist: "Imagine Dragons", photoArtist: "")],
            album: "Evolve",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "ZITTI E BUONI",
            artist: [Artist(nameArist: "Måneskin", photoArtist: "")],
            album: "Teatro d'ira - Vol. I",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "The Emptiness Machine",
            artist: [Artist(nameArist: "Linkin Park", photoArtist: "")],
            album: "From Zero",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Bohemian Rhapsody",
            artist: [Artist(nameArist: "Queen", photoArtist: "")],
            album: "A Night at the Opera",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Smells Like Teen Spirit",
            artist: [Artist(nameArist: "Nirvana", photoArtist: "")],
            album: "Nevermind",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Do I Wanna Know?",
            artist: [Artist(nameArist: "Arctic Monkeys", photoArtist: "")],
            album: "AM",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Seven Nation Army",
            artist: [Artist(nameArist: "The White Stripes", photoArtist: "")],
            album: "Elephant",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Mr. Brightside",
            artist: [Artist(nameArist: "The Killers", photoArtist: "")],
            album: "Hot Fuss",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Creep",
            artist: [Artist(nameArist: "Radiohead", photoArtist: "")],
            album: "Pablo Honey",
            genre: [.rock],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Kill Bill",
            artist: [Artist(nameArist: "SZA", photoArtist: "")],
            album: "SOS",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Leave The Door Open",
            artist: [Artist(nameArist: "Silk Sonic", photoArtist: "")],
            album: "An Evening with Silk Sonic",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Redbone",
            artist: [Artist(nameArist: "Childish Gambino", photoArtist: "")],
            album: "Awaken, My Love!",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Location",
            artist: [Artist(nameArist: "Khalid", photoArtist: "")],
            album: "American Teen",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Starboy",
            artist: [Artist(nameArist: "The Weeknd feat. Daft Punk", photoArtist: "")],
            album: "Starboy",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Snooze",
            artist: [Artist(nameArist: "SZA", photoArtist: "")],
            album: "SOS",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Best Part",
            artist: [Artist(nameArist: "Daniel Caesar feat. H.E.R.", photoArtist: "")],
            album: "Freudian",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Crazy in Love",
            artist: [Artist(nameArist: "Beyoncé feat. Jay-Z", photoArtist: "")],
            album: "Dangerously in Love",
            genre: [.rnb],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Easy On Me",
            artist: [Artist(nameArist: "Adele", photoArtist: "")],
            album: "30",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Rolling in the Deep",
            artist: [Artist(nameArist: "Adele", photoArtist: "")],
            album: "21",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Come Away With Me",
            artist: [Artist(nameArist: "Norah Jones", photoArtist: "")],
            album: "Come Away With Me",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Rehab",
            artist: [Artist(nameArist: "Amy Winehouse", photoArtist: "")],
            album: "Back to Black",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Back to Black",
            artist: [Artist(nameArist: "Amy Winehouse", photoArtist: "")],
            album: "Back to Black",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "All of Me",
            artist: [Artist(nameArist: "John Legend", photoArtist: "")],
            album: "Love in the Future",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Respect",
            artist: [Artist(nameArist: "Aretha Franklin", photoArtist: "")],
            album: "I Never Loved a Man the Way I Love You",
            genre: [.soul],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Take Five",
            artist: [Artist(nameArist: "The Dave Brubeck Quartet", photoArtist: "")],
            album: "Time Out",
            genre: [.jazz],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "So What",
            artist: [Artist(nameArist: "Miles Davis", photoArtist: "")],
            album: "Kind of Blue",
            genre: [.jazz],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Fly Me to the Moon",
            artist: [Artist(nameArist: "Frank Sinatra", photoArtist: "")],
            album: "It Might as Well Be Swing",
            genre: [.jazz],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "What a Wonderful World",
            artist: [Artist(nameArist: "Louis Armstrong", photoArtist: "")],
            album: "What a Wonderful World",
            genre: [.jazz],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Feeling Good",
            artist: [Artist(nameArist: "Nina Simone", photoArtist: "")],
            album: "I Put a Spell on You",
            genre: [.jazz],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "L-O-V-E",
            artist: [Artist(nameArist: "Nat King Cole", photoArtist: "")],
            album: "L-O-V-E",
            genre: [.jazz],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "The Thrill Is Gone",
            artist: [Artist(nameArist: "B.B. King", photoArtist: "")],
            album: "Completely Well",
            genre: [.blues],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Tennessee Whiskey",
            artist: [Artist(nameArist: "Chris Stapleton", photoArtist: "")],
            album: "Traveller",
            genre: [.blues],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Slow Dancing in a Burning Room",
            artist: [Artist(nameArist: "John Mayer", photoArtist: "")],
            album: "Continuum",
            genre: [.blues],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Pride and Joy",
            artist: [Artist(nameArist: "Stevie Ray Vaughan", photoArtist: "")],
            album: "Texas Flood",
            genre: [.blues],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Hoochie Coochie Man",
            artist: [Artist(nameArist: "Muddy Waters", photoArtist: "")],
            album: "The Best of Muddy Waters",
            genre: [.blues],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "One Kiss",
            artist: [Artist(nameArist: "Calvin Harris & Dua Lipa", photoArtist: "")],
            album: "One Kiss",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Get Lucky",
            artist: [Artist(nameArist: "Daft Punk feat. Pharrell Williams", photoArtist: "")],
            album: "Random Access Memories",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "L'Amour toujours",
            artist: [Artist(nameArist: "Gigi D'Agostino", photoArtist: "")],
            album: "L'Amour Toujours",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Fever",
            artist: [Artist(nameArist: "Dua Lipa & Angèle", photoArtist: "")],
            album: "Future Nostalgia",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Wake Me Up",
            artist: [Artist(nameArist: "Avicii", photoArtist: "")],
            album: "True",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Titanium",
            artist: [Artist(nameArist: "David Guetta feat. Sia", photoArtist: "")],
            album: "Nothing but the Beat",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Midnight City",
            artist: [Artist(nameArist: "M83", photoArtist: "")],
            album: "Hurry Up, We're Dreaming",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Strobe",
            artist: [Artist(nameArist: "deadmau5", photoArtist: "")],
            album: "For Lack of a Better Name",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Miracle",
            artist: [Artist(nameArist: "Calvin Harris & Ellie Goulding", photoArtist: "")],
            album: "Miracle",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Neverender",
            artist: [Artist(nameArist: "Justice & Tame Impala", photoArtist: "")],
            album: "Hyperdrama",
            genre: [.electro],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Three Little Birds",
            artist: [Artist(nameArist: "Bob Marley & The Wailers", photoArtist: "")],
            album: "Exodus",
            genre: [.reggae],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "No Woman, No Cry",
            artist: [Artist(nameArist: "Bob Marley & The Wailers", photoArtist: "")],
            album: "Natty Dread",
            genre: [.reggae],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Could You Be Loved",
            artist: [Artist(nameArist: "Bob Marley & The Wailers", photoArtist: "")],
            album: "Uprising",
            genre: [.reggae],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "It Wasn't Me",
            artist: [Artist(nameArist: "Shaggy", photoArtist: "")],
            album: "Hot Shot",
            genre: [.reggae],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Red Red Wine",
            artist: [Artist(nameArist: "UB40", photoArtist: "")],
            album: "Labour of Love",
            genre: [.reggae],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Bam Bam",
            artist: [Artist(nameArist: "Sister Nancy", photoArtist: "")],
            album: "One, Two",
            genre: [.reggae],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Despacito",
            artist: [Artist(nameArist: "Luis Fonsi feat. Daddy Yankee", photoArtist: "")],
            album: "Vida",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Tití Me Preguntó",
            artist: [Artist(nameArist: "Bad Bunny", photoArtist: "")],
            album: "Un Verano Sin Ti",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Dakiti",
            artist: [Artist(nameArist: "Bad Bunny & Jhay Cortez", photoArtist: "")],
            album: "El Último Tour Del Mundo",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Havana",
            artist: [Artist(nameArist: "Camila Cabello feat. Young Thug", photoArtist: "")],
            album: "Camila",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Mi Gente",
            artist: [Artist(nameArist: "J Balvin & Willy William", photoArtist: "")],
            album: "Vibras",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Tusa",
            artist: [Artist(nameArist: "KAROL G & Nicki Minaj", photoArtist: "")],
            album: "KG0516",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Bzrp Music Sessions, Vol. 53",
            artist: [Artist(nameArist: "Bizarrap & Shakira", photoArtist: "")],
            album: "Bzrp Music Sessions",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Pepas",
            artist: [Artist(nameArist: "Farruko", photoArtist: "")],
            album: "La 167",
            genre: [.latin],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Experience",
            artist: [Artist(nameArist: "Ludovico Einaudi", photoArtist: "")],
            album: "In a Time Lapse",
            genre: [.classical],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Nuvole Bianche",
            artist: [Artist(nameArist: "Ludovico Einaudi", photoArtist: "")],
            album: "Una Mattina",
            genre: [.classical],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Comptine d'un autre été : L'Après-midi",
            artist: [Artist(nameArist: "Yann Tiersen", photoArtist: "")],
            album: "Le Fabuleux Destin d'Amélie Poulain",
            genre: [.classical],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Clair de Lune",
            artist: [Artist(nameArist: "Claude Debussy", photoArtist: "")],
            album: "Suite bergamasque",
            genre: [.classical],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Les Quatre Saisons : Le Printemps",
            artist: [Artist(nameArist: "Antonio Vivaldi", photoArtist: "")],
            album: "Il cimento dell'armonia e dell'inventione",
            genre: [.classical],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "A Bar Song (Tipsy)",
            artist: [Artist(nameArist: "Shaboozey", photoArtist: "")],
            album: "Where I've Been, Isn't Where I'm Going",
            genre: [.country],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "TEXAS HOLD 'EM",
            artist: [Artist(nameArist: "Beyoncé", photoArtist: "")],
            album: "COWBOY CARTER",
            genre: [.country],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Last Night",
            artist: [Artist(nameArist: "Morgan Wallen", photoArtist: "")],
            album: "One Thing at a Time",
            genre: [.country],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Jolene",
            artist: [Artist(nameArist: "Dolly Parton", photoArtist: "")],
            album: "Jolene",
            genre: [.country],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Take Me Home, Country Roads",
            artist: [Artist(nameArist: "John Denver", photoArtist: "")],
            album: "Poems, Prayers & Promises",
            genre: [.country],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Stick Season",
            artist: [Artist(nameArist: "Noah Kahan", photoArtist: "")],
            album: "Stick Season",
            genre: [.folk],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Ho Hey",
            artist: [Artist(nameArist: "The Lumineers", photoArtist: "")],
            album: "The Lumineers",
            genre: [.folk],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Riptide",
            artist: [Artist(nameArist: "Vance Joy", photoArtist: "")],
            album: "Dream Your Life Away",
            genre: [.folk],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Fast Car",
            artist: [Artist(nameArist: "Tracy Chapman", photoArtist: "")],
            album: "Tracy Chapman",
            genre: [.folk],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Enter Sandman",
            artist: [Artist(nameArist: "Metallica", photoArtist: "")],
            album: "Metallica",
            genre: [.metal],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Chop Suey!",
            artist: [Artist(nameArist: "System Of A Down", photoArtist: "")],
            album: "Toxicity",
            genre: [.metal],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "Uptown Funk",
            artist: [Artist(nameArist: "Mark Ronson feat. Bruno Mars", photoArtist: "")],
            album: "Uptown Special",
            genre: [.funk],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
        Music(
            titre: "24K Magic",
            artist: [Artist(nameArist: "Bruno Mars", photoArtist: "")],
            album: "24K Magic",
            genre: [.funk],
            mood: [],
            moment: [],
            energie: [],
            image: ""
        ),
    ]
}

