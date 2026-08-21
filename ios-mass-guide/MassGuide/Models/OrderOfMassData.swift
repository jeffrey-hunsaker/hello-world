import Foundation

enum MassSection: String, CaseIterable, Codable, Hashable {
    case introductoryRites = "Introductory Rites"
    case liturgyOfTheWord = "Liturgy of the Word"
    case liturgyOfTheEucharist = "Liturgy of the Eucharist"
    case concludingRites = "Concluding Rites"
}

enum Speaker: String, Codable {
    case priest = "Priest"
    case peopleResponse = "People"       // the part you say/sing along with
    case all = "All"
    case instruction = "Instruction"     // stage direction, not spoken text
}

struct MassPart: Identifiable, Codable {
    let id: Int
    let section: MassSection
    let title: String
    let speaker: Speaker
    let text: String
}

/// The Order of Mass (Ordinary Form), people's and priest's parts, in the
/// current ICEL English translation of the Roman Missal, Third Typical
/// Edition (in use in the USA since the First Sunday of Advent 2011 — this
/// is the "updated" translation, replacing the pre-2011 responses like "And
/// also with you"). Only the priest's/deacon's cue lines are included, not
/// the full private or variable prayers (opening collects, prefaces, homily,
/// intercessions) — those are proper to each Mass and read from the missal;
/// what's reproduced verbatim here is what the assembly needs to follow
/// along and respond correctly, which is this app's actual job.
enum OrderOfMassData {

    static let parts: [MassPart] = [
        // MARK: Introductory Rites
        MassPart(id: 1, section: .introductoryRites, title: "Entrance", speaker: .instruction,
                  text: "Entrance chant or hymn while the priest and ministers process in."),
        MassPart(id: 2, section: .introductoryRites, title: "Sign of the Cross", speaker: .priest,
                  text: "In the name of the Father, and of the Son, and of the Holy Spirit."),
        MassPart(id: 3, section: .introductoryRites, title: "Sign of the Cross — Response", speaker: .peopleResponse,
                  text: "Amen."),
        MassPart(id: 4, section: .introductoryRites, title: "Greeting", speaker: .priest,
                  text: "The Lord be with you."),
        MassPart(id: 5, section: .introductoryRites, title: "Greeting — Response", speaker: .peopleResponse,
                  text: "And with your spirit."),
        MassPart(id: 6, section: .introductoryRites, title: "Penitential Act (Confiteor)", speaker: .all,
                  text: """
                  I confess to almighty God and to you, my brothers and sisters, that I have greatly sinned, \
                  in my thoughts and in my words, in what I have done and in what I have failed to do, \
                  through my fault, through my fault, through my most grievous fault; \
                  therefore I ask blessed Mary ever-Virgin, all the Angels and Saints, \
                  and you, my brothers and sisters, to pray for me to the Lord our God.
                  """),
        MassPart(id: 7, section: .introductoryRites, title: "Absolution — Response", speaker: .peopleResponse,
                  text: "Amen."),
        MassPart(id: 8, section: .introductoryRites, title: "Kyrie", speaker: .all,
                  text: """
                  Lord, have mercy. Lord, have mercy.
                  Christ, have mercy. Christ, have mercy.
                  Lord, have mercy. Lord, have mercy.
                  """),
        MassPart(id: 9, section: .introductoryRites, title: "Gloria (Sundays outside Advent & Lent)", speaker: .all,
                  text: """
                  Glory to God in the highest, and on earth peace to people of good will. \
                  We praise you, we bless you, we adore you, we glorify you, \
                  we give you thanks for your great glory, \
                  Lord God, heavenly King, O God, almighty Father. \
                  Lord Jesus Christ, Only Begotten Son, Lord God, Lamb of God, Son of the Father, \
                  you take away the sins of the world, have mercy on us; \
                  you take away the sins of the world, receive our prayer; \
                  you are seated at the right hand of the Father, have mercy on us. \
                  For you alone are the Holy One, you alone are the Lord, \
                  you alone are the Most High, Jesus Christ, with the Holy Spirit, \
                  in the glory of God the Father. Amen.
                  """),
        MassPart(id: 10, section: .introductoryRites, title: "Collect", speaker: .priest,
                  text: "Let us pray. (The priest prays the Collect proper to today's Mass; found in the missal.)"),
        MassPart(id: 11, section: .introductoryRites, title: "Collect — Response", speaker: .peopleResponse,
                  text: "Amen."),

        // MARK: Liturgy of the Word
        MassPart(id: 12, section: .liturgyOfTheWord, title: "First Reading", speaker: .instruction,
                  text: "Today's First Reading — see the Readings tab for the citation and text."),
        MassPart(id: 13, section: .liturgyOfTheWord, title: "First Reading — Conclusion", speaker: .priest,
                  text: "The word of the Lord."),
        MassPart(id: 14, section: .liturgyOfTheWord, title: "First Reading — Response", speaker: .peopleResponse,
                  text: "Thanks be to God."),
        MassPart(id: 15, section: .liturgyOfTheWord, title: "Responsorial Psalm", speaker: .instruction,
                  text: "Today's Psalm — the cantor sings the verses; the assembly sings the response after each. See the Readings tab."),
        MassPart(id: 16, section: .liturgyOfTheWord, title: "Second Reading", speaker: .instruction,
                  text: "Today's Second Reading (Sundays and solemnities) — see the Readings tab."),
        MassPart(id: 17, section: .liturgyOfTheWord, title: "Second Reading — Conclusion", speaker: .priest,
                  text: "The word of the Lord."),
        MassPart(id: 18, section: .liturgyOfTheWord, title: "Second Reading — Response", speaker: .peopleResponse,
                  text: "Thanks be to God."),
        MassPart(id: 19, section: .liturgyOfTheWord, title: "Gospel Acclamation", speaker: .all,
                  text: "Alleluia, alleluia, alleluia. (Replaced by an acclamation of praise to Christ during Lent, without \"Alleluia.\")"),
        MassPart(id: 20, section: .liturgyOfTheWord, title: "Gospel — Greeting", speaker: .priest,
                  text: "The Lord be with you."),
        MassPart(id: 21, section: .liturgyOfTheWord, title: "Gospel — Response", speaker: .peopleResponse,
                  text: "And with your spirit."),
        MassPart(id: 22, section: .liturgyOfTheWord, title: "Gospel — Announcement", speaker: .priest,
                  text: "A reading from the holy Gospel according to N."),
        MassPart(id: 23, section: .liturgyOfTheWord, title: "Gospel — Response", speaker: .peopleResponse,
                  text: "Glory to you, O Lord."),
        MassPart(id: 24, section: .liturgyOfTheWord, title: "Gospel", speaker: .instruction,
                  text: "Today's Gospel — see the Readings tab for the citation and text."),
        MassPart(id: 25, section: .liturgyOfTheWord, title: "Gospel — Conclusion", speaker: .priest,
                  text: "The Gospel of the Lord."),
        MassPart(id: 26, section: .liturgyOfTheWord, title: "Gospel — Response", speaker: .peopleResponse,
                  text: "Praise to you, Lord Jesus Christ."),
        MassPart(id: 27, section: .liturgyOfTheWord, title: "Homily", speaker: .instruction,
                  text: "The priest or deacon preaches on today's readings."),
        MassPart(id: 28, section: .liturgyOfTheWord, title: "Profession of Faith — Nicene Creed", speaker: .all,
                  text: """
                  I believe in one God, the Father almighty, maker of heaven and earth, \
                  of all things visible and invisible. \
                  I believe in one Lord Jesus Christ, the Only Begotten Son of God, \
                  born of the Father before all ages. \
                  God from God, Light from Light, true God from true God, \
                  begotten, not made, consubstantial with the Father; through him all things were made. \
                  For us men and for our salvation he came down from heaven, \
                  and by the Holy Spirit was incarnate of the Virgin Mary, and became man. \
                  For our sake he was crucified under Pontius Pilate, \
                  he suffered death and was buried, \
                  and rose again on the third day in accordance with the Scriptures. \
                  He ascended into heaven and is seated at the right hand of the Father. \
                  He will come again in glory to judge the living and the dead \
                  and his kingdom will have no end. \
                  I believe in the Holy Spirit, the Lord, the giver of life, \
                  who proceeds from the Father and the Son, \
                  who with the Father and the Son is adored and glorified, \
                  who has spoken through the prophets. \
                  I believe in one, holy, catholic and apostolic Church. \
                  I confess one Baptism for the forgiveness of sins \
                  and I look forward to the resurrection of the dead \
                  and the life of the world to come. Amen.
                  """),
        MassPart(id: 29, section: .liturgyOfTheWord, title: "Universal Prayer (Prayer of the Faithful)", speaker: .instruction,
                  text: "A series of intentions is read; a common response is \"Lord, hear our prayer\" (the exact wording is announced before the intentions begin)."),

        // MARK: Liturgy of the Eucharist
        MassPart(id: 30, section: .liturgyOfTheEucharist, title: "Preparation of the Gifts", speaker: .instruction,
                  text: "The altar is prepared and the offertory collection/procession takes place, often with a hymn."),
        MassPart(id: 31, section: .liturgyOfTheEucharist, title: "Invitation to Prayer", speaker: .priest,
                  text: "Pray, brothers and sisters, that my sacrifice and yours may be acceptable to God, the almighty Father."),
        MassPart(id: 32, section: .liturgyOfTheEucharist, title: "Invitation to Prayer — Response", speaker: .peopleResponse,
                  text: """
                  May the Lord accept the sacrifice at your hands \
                  for the praise and glory of his name, \
                  for our good and the good of all his holy Church.
                  """),
        MassPart(id: 33, section: .liturgyOfTheEucharist, title: "Prayer over the Offerings — Response", speaker: .peopleResponse,
                  text: "Amen."),
        MassPart(id: 34, section: .liturgyOfTheEucharist, title: "Preface Dialogue", speaker: .priest,
                  text: "The Lord be with you."),
        MassPart(id: 35, section: .liturgyOfTheEucharist, title: "Preface Dialogue — Response", speaker: .peopleResponse,
                  text: "And with your spirit."),
        MassPart(id: 36, section: .liturgyOfTheEucharist, title: "Preface Dialogue", speaker: .priest,
                  text: "Lift up your hearts."),
        MassPart(id: 37, section: .liturgyOfTheEucharist, title: "Preface Dialogue — Response", speaker: .peopleResponse,
                  text: "We lift them up to the Lord."),
        MassPart(id: 38, section: .liturgyOfTheEucharist, title: "Preface Dialogue", speaker: .priest,
                  text: "Let us give thanks to the Lord our God."),
        MassPart(id: 39, section: .liturgyOfTheEucharist, title: "Preface Dialogue — Response", speaker: .peopleResponse,
                  text: "It is right and just."),
        MassPart(id: 40, section: .liturgyOfTheEucharist, title: "Preface", speaker: .instruction,
                  text: "The priest prays the Preface proper to today's Mass or season, leading into the Holy, Holy, Holy."),
        MassPart(id: 41, section: .liturgyOfTheEucharist, title: "Sanctus (Holy, Holy, Holy)", speaker: .all,
                  text: """
                  Holy, Holy, Holy Lord God of hosts. \
                  Heaven and earth are full of your glory. \
                  Hosanna in the highest. \
                  Blessed is he who comes in the name of the Lord. \
                  Hosanna in the highest.
                  """),
        MassPart(id: 42, section: .liturgyOfTheEucharist, title: "Eucharistic Prayer", speaker: .instruction,
                  text: "The priest prays the Eucharistic Prayer (one of several forms), including the Words of Institution over the bread and wine."),
        MassPart(id: 43, section: .liturgyOfTheEucharist, title: "Memorial Acclamation", speaker: .priest,
                  text: "The mystery of faith."),
        MassPart(id: 44, section: .liturgyOfTheEucharist, title: "Memorial Acclamation — Response", speaker: .peopleResponse,
                  text: """
                  We proclaim your Death, O Lord, and profess your Resurrection until you come again. \
                  (One of three options the priest announces beforehand; this is the most common.)
                  """),
        MassPart(id: 45, section: .liturgyOfTheEucharist, title: "Great Amen", speaker: .peopleResponse,
                  text: "Amen."),
        MassPart(id: 46, section: .liturgyOfTheEucharist, title: "The Lord's Prayer", speaker: .all,
                  text: """
                  Our Father, who art in heaven, hallowed be thy name; \
                  thy kingdom come, thy will be done on earth as it is in heaven. \
                  Give us this day our daily bread; \
                  and forgive us our trespasses, \
                  as we forgive those who trespass against us; \
                  and lead us not into temptation, but deliver us from evil.
                  """),
        MassPart(id: 47, section: .liturgyOfTheEucharist, title: "Embolism — Response", speaker: .peopleResponse,
                  text: "For the kingdom, the power and the glory are yours now and for ever."),
        MassPart(id: 48, section: .liturgyOfTheEucharist, title: "Sign of Peace", speaker: .priest,
                  text: "The peace of the Lord be with you always."),
        MassPart(id: 49, section: .liturgyOfTheEucharist, title: "Sign of Peace — Response", speaker: .peopleResponse,
                  text: "And with your spirit."),
        MassPart(id: 50, section: .liturgyOfTheEucharist, title: "Agnus Dei (Lamb of God)", speaker: .all,
                  text: """
                  Lamb of God, you take away the sins of the world, have mercy on us. \
                  Lamb of God, you take away the sins of the world, have mercy on us. \
                  Lamb of God, you take away the sins of the world, grant us peace.
                  """),
        MassPart(id: 51, section: .liturgyOfTheEucharist, title: "Invitation to Communion", speaker: .priest,
                  text: "Behold the Lamb of God, behold him who takes away the sins of the world. Blessed are those called to the supper of the Lamb."),
        MassPart(id: 52, section: .liturgyOfTheEucharist, title: "Invitation to Communion — Response", speaker: .peopleResponse,
                  text: """
                  Lord, I am not worthy that you should enter under my roof, \
                  but only say the word and my soul shall be healed.
                  """),
        MassPart(id: 53, section: .liturgyOfTheEucharist, title: "Communion", speaker: .instruction,
                  text: "Holy Communion is distributed, often accompanied by a hymn."),
        MassPart(id: 54, section: .liturgyOfTheEucharist, title: "Prayer after Communion — Response", speaker: .peopleResponse,
                  text: "Amen."),

        // MARK: Concluding Rites
        MassPart(id: 55, section: .concludingRites, title: "Announcements", speaker: .instruction,
                  text: "Brief parish announcements, if any."),
        MassPart(id: 56, section: .concludingRites, title: "Greeting", speaker: .priest,
                  text: "The Lord be with you."),
        MassPart(id: 57, section: .concludingRites, title: "Greeting — Response", speaker: .peopleResponse,
                  text: "And with your spirit."),
        MassPart(id: 58, section: .concludingRites, title: "Final Blessing", speaker: .priest,
                  text: "May almighty God bless you, the Father, and the Son, and the Holy Spirit."),
        MassPart(id: 59, section: .concludingRites, title: "Final Blessing — Response", speaker: .peopleResponse,
                  text: "Amen."),
        MassPart(id: 60, section: .concludingRites, title: "Dismissal", speaker: .priest,
                  text: "Go forth, the Mass is ended. (Or: Go and announce the Gospel of the Lord. / Go in peace, glorifying the Lord by your life. / Go in peace.)"),
        MassPart(id: 61, section: .concludingRites, title: "Dismissal — Response", speaker: .peopleResponse,
                  text: "Thanks be to God."),
    ]
}
