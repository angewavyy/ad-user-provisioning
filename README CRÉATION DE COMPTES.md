# Automatisation de la création de comptes Active Directory

Script PowerShell permettant de créer en masse des comptes utilisateurs Active Directory à partir d'un fichier CSV, avec journalisation complète des opérations.

## Contexte

Dans un environnement d'entreprise, la création manuelle de comptes AD (arrivées, campagnes de recrutement, ouvertures de service) est chronophage et source d'erreurs. Ce script automatise le processus de bout en bout : création du compte, rattachement à l'unité d'organisation (OU) et au groupe adéquats, génération d'un mot de passe temporaire sécurisé, et export d'un rapport détaillé.

## Fonctionnalités

- Création d'utilisateurs AD en masse à partir d'un fichier CSV
- Génération automatique d'un mot de passe temporaire conforme à une politique de complexité (majuscules, minuscules, chiffres, caractères spéciaux)
- Changement de mot de passe forcé à la première connexion
- Attribution automatique de l'OU et du groupe de sécurité
- Détection des comptes déjà existants (évite les doublons)
- Journal d'exécution exporté en CSV (succès / échecs, message d'erreur détaillé)
- Gestion des erreurs avec retour visuel dans la console (couleurs)

## Prérequis

- Windows Server avec le rôle Active Directory Domain Services
- Module PowerShell `ActiveDirectory` (RSAT) installé sur le poste d'exécution
- Droits de création de comptes sur les OU concernées

## Utilisation

```powershell
.\New-ADUsersFromCSV.ps1 -CsvPath ".\utilisateurs.csv"
```

Paramètre optionnel pour choisir l'emplacement du log :

```powershell
.\New-ADUsersFromCSV.ps1 -CsvPath ".\utilisateurs.csv" -LogPath ".\rapport.csv"
```

### Format du fichier CSV

| Colonne  | Description                                  |
|----------|-----------------------------------------------|
| Prenom   | Prénom de l'utilisateur                        |
| Nom      | Nom de l'utilisateur                           |
| Login    | Identifiant de connexion (SamAccountName)      |
| Service  | Département / service                          |
| OU       | Distinguished Name de l'unité d'organisation   |
| Groupe   | Groupe de sécurité AD à associer                |

Un exemple est fourni dans `utilisateurs-exemple.csv`.

## Exemple de sortie

```
[OK] Jean Dupont (jdupont) créé.
[OK] Marie Lefevre (mlefevre) créé.
[ECHEC] Paul Nguema (pnguema) : Le compte 'pnguema' existe déjà.

Traitement terminé. 2 compte(s) créé(s), 1 échec(s).
Journal détaillé exporté vers : .\log-creation-comptes.csv
```

## Compétences mobilisées

Active Directory, PowerShell, gestion des identités, sécurité des mots de passe, automatisation IT.

## Auteur

Ange Bert Moundouyouka — Administrateur Systèmes & Réseaux
