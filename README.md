
# AniMatch

## Table of Contents
1. [Overview](#Overview)
2. [Product Spec](#Product-Spec)
3. [Wireframes](#Wireframes)
4. [Schema](#Schema)

## Overview

### Description
AniMatch is a personalized anime recommendation app where users take a quiz on their favorite **genres, themes, and character types**. Based on their answers, the app generates **anime recommendations** and lets users track their **watchlist and completed anime**.

### App Evaluation
- **Category:** Entertainment / Social
- **Mobile:** Mobile-first quiz experience with watchlist tracking and optional notifications
- **Story:** Helps anime fans avoid the struggle of “What should I watch next?” by recommending shows based on personal taste
- **Market:** Huge and growing global anime audience (Crunchyroll, Netflix, Funimation, etc.)
- **Habit:** Users return after finishing an anime to get new recommendations and update watchlist
- **Scope:** Realistic and achievable within course timeline (Quiz → Results → Watchlist → Profile)

---

## Product Spec

### 1. User Stories (Required and Optional)

**Required Must-have Stories**
* User can create an account (Sign Up)
* User can log in / log out
* User can take a 4-step anime quiz (Genres → Themes → Characters → Summary)
* User receives personalized anime results
* User can view anime details (synopsis, rating, genres, etc.)
* User can add anime to a Watchlist
* User can mark anime as completed
* User can view Watchlist (ongoing + completed)

**Optional**
* Episode progress tracking (e.g., Ep 7 / 12)
* User ratings for anime
* Push notifications for new recommendations
* Avatar / profile customization
* Import anime watch history from external anime platforms
* Social comparison with friends

---

### 2. Screen Archetypes

- [ ] **Launch Screen**
  * Branding intro
- [ ] **Login Screen**
  * User can log into an existing account
- [ ] **Sign Up Screen**
  * User can create an account
- [ ] **Home Screen**
  * Start quiz + view recommendations + continue watching
- [ ] **Quiz 1 — Genres**
  * User selects preferred genres
- [ ] **Quiz 2 — Themes**
  * User selects preferred story themes
- [ ] **Quiz 3 — Characters**
  * User selects favorite character types
- [ ] **Quiz 4 — Summary**
  * User reviews answers and submits to generate recommendations
- [ ] **Results Screen**
  * User sees recommended anime based on quiz
- [ ] **Anime Detail Screen**
  * User views synopsis, rating, genres + add to Watchlist buttons
- [ ] **Watchlist Screen**
  * User views ongoing and completed anime
- [ ] **Profile Screen**
  * User sees stats and can navigate to Settings
- [ ] **Settings Screen**
  * Display mode, accent color, and account settings

---

### 3. Navigation

**Tab Navigation** (Tab to Screen)
- Home
- Quiz
- Watchlist
- Profile

**Flow Navigation** (Screen to Screen)
- Launch Screen → Login
- Login → Home OR Sign Up
- Sign Up → Home
- Home → Quiz start
- Quiz → Next quiz step → Summary → Results
- Results → Anime Detail
- Anime Detail → Watchlist
- Profile → Settings
- Settings → Profile
- Logout → Login

---

## Wireframes

| Screen | Image |
|--------|--------|
| Launch | ![](/wireframes/launchScreen.png) |
| Login | ![](/wireframes/login.png) |
| Sign Up | ![](/wireframes/signUp.png) |
| Home | ![](/wireframes/home.png) |
| Genres | ![](/wireframes/genres.png) |
| Themes | ![](/wireframes/themes.png) |
| Characters | ![](/wireframes/characters.png) |
| Summary | ![](/wireframes/summary.png) |
| Results | ![](/wireframes/results.png) |
| Anime Detail | ![](/wireframes/animeDetail.png) |
| Watchlist | ![](/wireframes/watchlist.png) |
| Profile | ![](/wireframes/profile.png) |
| Settings | ![](/wireframes/settings.png) |

### [BONUS] Digital Wireframes & Mockups
![](/wireframes/overview.png)

### [BONUS] Interactive Prototype
![](/wireframes/prototype.gif)

---

## Schema

### Models

**User**
| Property | Type | Description |
|----------|------|-------------|
| userId | String | Unique identifier for each user |
| username | String | Display name |
| email | String | Login email |
| password | String | Login password |
| avatar | File/String | Profile image (optional) |
| accentColor | String | Saved accent color preference |
| displayMode | String | System / Light / Dark mode |
| stats | Object | Completed count, watching count, avg rating |

**Anime**
| Property | Type | Description |
|----------|------|-------------|
| animeId | String | Unique identifier |
| title | String | Anime name |
| image | File/String | Cover image |
| synopsis | String | Anime description |
| genres | Array | List of genres |
| themes | Array | List of themes |
| characters | Array | Character types |
| rating | Number | Average rating |
| episodes | Number | Episode count |

**Watchlist**
| Property | Type | Description |
|----------|------|-------------|
| userId | String | Owner of list |
| animeId | String | Anime saved |
| progress | Number | Episode progress (optional) |
| status | String | "Watching" or "Completed" |
| userRating | Number | Optional user rating |

---

### Networking

| Screen | Network Requests |
|--------|------------------|
| Login / Sign Up | `[POST] /auth/login` • `[POST] /auth/register` |
| Home | `[GET] /anime/recommended` |
| Quiz | `[GET] /quiz/options` • `[POST] /quiz/submit` |
| Results | `[GET] /anime/recommended` |
| Anime Detail | `[GET] /anime/:id` • `[POST] /watchlist/add` |
| Watchlist | `[GET] /watchlist/:userId` • `[POST] /watchlist/update` |
| Profile | `[GET] /user/:id` |
| Settings | `[POST] /settings/update` |
| Logout | `[POST] /auth/logout` |

---
# Milestone 8 - Progress

## Unit 8 — Sprint Planning Progress

- [x] GitHub Project Board created
- [x] Sprint 1 / Sprint 2 / Sprint 3 milestones created
- [x] Issues created for all required features
- [x] Issues assigned to milestones
- [x] Issues added to Sprint Board
- [x] Board shared with codepathreview

## Media

![](/demos/milestone8.gif)

---
# Milestone 9 - Progress

## Unit 9 — Sprint 2 Build Progress

- [x] Quiz Screen 1 — Genres (multi-select + Continue)
- [x] Quiz Screen 2 — Themes (multi-select + Continue)
- [x] Quiz Screen 3 — Characters (multi-select + Continue)
- [x] Quiz Screen 4 — Summary (shows selected Genres / Themes / Characters)
- [x] "Generate Recommendations" → Results navigation
- [x] Results Screen displays anime recommendations (horizontal list)
- [x] Tap recommendation → opens Anime Detail screen
- [x] Anime Detail screen shows poster, title, genres & synopsis
- [x] Back navigation from Anime Detail returns to Results screen
- [x] Add to Watchlist + Mark Completed buttons functional (mock storage)

## Media

![](/demos/milestone9.gif)

---
# Milestone 10 - Progress

## Unit 10 — Sprint 3 Build Progress

- [x] Full Taste Quiz architecture implemented (Experienced + New-to-Anime flows)  
- [x] TasteAnimePickerView (experienced users) w/ search, popular rails & selection  
- [x] TasteNewToAnimeView w/ multi-section chip selector  
- [x] Search integrated directly with Jikan (async/await)  
- [x] Genre + Theme extraction from selected anime  
- [x] Personalized recommendations using TasteProfile logic  
- [x] Recommendation filtering (remove previously selected anime)
- [x] TasteQuizResultsView with multi-sort (Best Match, Popular, Highest Rated)
- [x] Carousel layout with scaling and center-focused animation  
- [x] AnimeDetailView wired from Taste Results  
- [x] Beginner recommendation generation based on chips  
- [x] Taste profile saved + persisted (TasteProfileStore / Firestore integration)
- [x] Store latest quiz results to Firestore (TasteQuizResultStore)
- [x] Load previously-generated results
- [x] Re-run quiz anytime from Home CTA

### UI & Theming Enhancements
- [x] Complete design overhaul matching updated theme system  
- [x] Full dark/light mode support  
- [x] Custom user Accent Color applied across app  
- [x] New theming & Color system (.aniAccent, .aniBackground, etc.)
- [x] Global background rework (.systemBackground based)  
- [x] Global text colors flipped per appearance (UIColor.label)  

### Core App Improvements
- [x] Polished Search experience (debounced search, sorting & filters)
- [x] Watchlist fully functional w/ Completed section  
- [x] Local persistence for watchlist entries  
- [x] Cleaned unused assets & removed outdated files  

Originally, the concept for AniMatch centered on a guided filtering system based on genres, themes, and favorite shows. However, throughout development, the quiz implementation evolved into something that functions more like the primary recommendation method rather than just a filter. Because of that shift, the idea changed direction to make the quiz the main entry point into personalized recommendations. The search and browsing features are still included, but the quiz now drives the core personalized experience rather than acting as a secondary filtering tool. This change allowed the project to remain focused on recommendation logic while still showcasing curated categories, real-time search, and user tracking features.

## Media

Click the image below to be directed to the YouTube demonstration video.

[![Watch the video](https://i.imgur.com/sfcgN7E.png)](https://www.youtube.com/watch?v=zACWRpopUoc)


