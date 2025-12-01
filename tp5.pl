
% PARTIE 1 : BASE STATIQUE


% Symptômes possibles
symptome(fievre).
symptome(toux).
symptome(mal_gorge).
symptome(fatigue).
symptome(courbatures).
symptome(mal_tete).
symptome(eternuements).
symptome(nez_qui_coule).

% Symptômes des patients fictifs (base statique)
symptome_patient(p1, fievre).
symptome_patient(p1, toux).
symptome_patient(p1, fatigue).

% Définition des maladies (statique)
maladie(grippe) :-
    symptome_patient(P, fievre),
    symptome_patient(P, courbatures),
    symptome_patient(P, fatigue).

maladie(angine) :-
    symptome_patient(P, mal_gorge),
    symptome_patient(P, fievre).

maladie(covid) :-
    symptome_patient(P, fievre),
    symptome_patient(P, toux),
    symptome_patient(P, fatigue).

maladie(allergie) :-
    symptome_patient(P, eternuements),
    symptome_patient(P, nez_qui_coule),
    \+ symptome_patient(P, fievre).

% Diagnostic statique
diagnostic(Patient, Maladie) :-
    maladie(Maladie),
    symptome_patient(Patient, _).



% PARTIE 2 : INTERACTION UTILISATEUR


:- dynamic reponse/2.


poser_question(Symptome) :-
    write('Avez-vous '), write(Symptome), write(' ? (o/n) : '),
    read(Reponse),
    assert(reponse(Symptome, Reponse)).

% Vérification d'un symptôme pour l'utilisateur
a_symptome(S) :-
    reponse(S, o), !.

a_symptome(S) :-
    reponse(S, n), !, fail.

a_symptome(S) :-
    poser_question(S),
    a_symptome(S).

% Maladies basées sur les réponses de l'utilisateur
maladie_utilisateur(grippe) :-
    a_symptome(fievre),
    a_symptome(courbatures),
    a_symptome(fatigue).

maladie_utilisateur(angine) :-
    a_symptome(mal_gorge),
    a_symptome(fievre).

maladie_utilisateur(covid) :-
    a_symptome(fievre),
    a_symptome(toux),
    a_symptome(fatigue).

maladie_utilisateur(allergie) :-
    a_symptome(eternuements),
    a_symptome(nez_qui_coule),
    \+ a_symptome(fievre).

% Trouver les maladies compatibles
trouver_maladies(L) :-
    findall(M, maladie_utilisateur(M), L).

% Affichage
afficher_resultats([]) :-
    write('Aucune maladie correspondante.'), nl.

afficher_resultats(L) :-
    write('Vous pourriez avoir : '), write(L), nl.

% Point d'entrée principal
expert :-
    retractall(reponse(_,_)),   % efface anciennes réponses
    trouver_maladies(L),
    afficher_resultats(L).


% PARTIE 3 : EXPLICATION

symptomes_maladie(grippe, [fievre, courbatures, fatigue]).
symptomes_maladie(angine, [mal_gorge, fievre]).
symptomes_maladie(covid, [fievre, toux, fatigue]).
symptomes_maladie(allergie, [eternuements, nez_qui_coule]).

explication(M) :-
    symptomes_maladie(M, Liste),
    include(reponse_oui, Liste, Confirmes),
    write('Vous pourriez avoir '), write(M),
    write(' car vous avez : '), write(Confirmes), nl.

reponse_oui(S) :-
    reponse(S, o).
