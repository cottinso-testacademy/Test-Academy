*** Settings ***  
Resource    communclaudejenkins.resource
Suite Setup    Ouvrir Le Navigateur Et Accéder A La Page d'Accueil
Suite Teardown    Fermer Le Navigateur
Test Setup    Revenir A La Page d'Accueil Sans Session
Test Template    Un Message D'Erreur Doit Etre Visible Après Une Connexion Incorrecte


*** Test Cases ***
#casdetest                                         #nom_utilisateur             #mot_de_passe
Test nom utilisateur valide et mdp vide              robot                        ${EMPTY}
Test nom utilisateur valide et mdp non valide        robot                        nonvalide
Test nom utilisateur non valide et mdp vide          nonvalide                    ${EMPTY}
Test nom utilisateur non valide et mdp valide        nonvalide                    robot
Test nom utilisateur non valide et mdp non valide    nonvalide                    nonvalide
Test nom utilisateur vide et mdp non valide          ${EMPTY}                     nonvalide
Test nom utilisateur vide et mdp valide              ${EMPTY}                     robot
Test nom utilisateur vide et mdp vide                ${EMPTY}                     ${EMPTY}

 
*** Keywords ***

Un Message D'Erreur Doit Etre Visible Après Une Connexion Incorrecte
    [Arguments]    ${nom_utilisateur}    ${mot_de_passe}
    Accéder A La Page De Connexion
    Entrer Le Nom D'Utilisateur    ${nom_utilisateur}
    Entrer Le Mot De Passe    ${mot_de_passe} 
    Soumettre Le Formulaire De Connexion    
    Vérifier Que Le Message d'Erreur Est Visible

Vérifier Que Le Message d'Erreur Est Visible
    Wait Until Element Is Visible    ${ESPACE POUR AFFICHER LES ERREURS}    
    #Element Text Should Be     ${ESPACE POUR AFFICHER LES ERREURS}   Invalid username or email
    #Element Text Should Be     ${ESPACE POUR AFFICHER LES ERREURS}   The password you entered for the username test is incorrect.


