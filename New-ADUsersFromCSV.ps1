<#
.SYNOPSIS
    Création automatisée de comptes utilisateurs Active Directory à partir d'un fichier CSV.

.DESCRIPTION
    Ce script lit une liste d'utilisateurs depuis un fichier CSV et crée automatiquement
    les comptes correspondants dans Active Directory : attribution de l'OU, du groupe,
    génération d'un mot de passe temporaire, activation du compte et export d'un
    journal (log) de toutes les opérations (succès/échecs).

.PARAMETER CsvPath
    Chemin du fichier CSV contenant les utilisateurs à créer.

.PARAMETER LogPath
    Chemin du fichier de log généré (par défaut : .\log-creation-comptes.csv).

.EXAMPLE
    .\New-ADUsersFromCSV.ps1 -CsvPath ".\utilisateurs.csv"

.NOTES
    Auteur  : Ange Bert Moundouyouka
    Module requis : ActiveDirectory (RSAT)

    Format attendu du CSV (en-têtes) :
    Prenom,Nom,Login,Service,OU,Groupe

    Exemple :
    Prenom,Nom,Login,Service,OU,Groupe
    Jean,Dupont,jdupont,Comptabilite,"OU=Comptabilite,OU=Utilisateurs,DC=entreprise,DC=local",GRP-Comptabilite
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$CsvPath,

    [string]$LogPath = ".\log-creation-comptes.csv"
)

# Vérifie que le module ActiveDirectory est disponible
if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Error "Le module ActiveDirectory (RSAT) n'est pas installé sur ce poste."
    exit 1
}
Import-Module ActiveDirectory

# Vérifie que le fichier CSV existe
if (-not (Test-Path $CsvPath)) {
    Write-Error "Fichier CSV introuvable : $CsvPath"
    exit 1
}

$utilisateurs = Import-Csv -Path $CsvPath
$resultats = @()

function New-MotDePasseTemporaire {
    # Génère un mot de passe temporaire aléatoire conforme à une politique de complexité classique
    $majuscules = 'ABCDEFGHJKLMNPQRSTUVWXYZ'.ToCharArray()
    $minuscules = 'abcdefghijkmnpqrstuvwxyz'.ToCharArray()
    $chiffres   = '23456789'.ToCharArray()
    $speciaux   = '!@#$%*?'.ToCharArray()

    $motDePasse  = ($majuscules | Get-Random -Count 2) -join ''
    $motDePasse += ($minuscules | Get-Random -Count 4) -join ''
    $motDePasse += ($chiffres   | Get-Random -Count 2) -join ''
    $motDePasse += ($speciaux   | Get-Random -Count 2) -join ''

    return -join ($motDePasse.ToCharArray() | Get-Random -Count $motDePasse.Length)
}

foreach ($u in $utilisateurs) {

    $prenom  = $u.Prenom.Trim()
    $nom     = $u.Nom.Trim()
    $login   = $u.Login.Trim()
    $service = $u.Service.Trim()
    $ou      = $u.OU.Trim()
    $groupe  = $u.Groupe.Trim()

    $nomComplet = "$prenom $nom"
    $statut     = "OK"
    $message    = ""

    try {
        # Vérifie si le compte existe déjà
        if (Get-ADUser -Filter "SamAccountName -eq '$login'" -ErrorAction SilentlyContinue) {
            throw "Le compte '$login' existe déjà."
        }

        $motDePasse = New-MotDePasseTemporaire
        $motDePasseSecurise = ConvertTo-SecureString $motDePasse -AsPlainText -Force

        New-ADUser `
            -Name $nomComplet `
            -GivenName $prenom `
            -Surname $nom `
            -SamAccountName $login `
            -UserPrincipalName "$login@entreprise.local" `
            -Path $ou `
            -Department $service `
            -AccountPassword $motDePasseSecurise `
            -Enabled $true `
            -ChangePasswordAtLogon $true

        if ($groupe) {
            Add-ADGroupMember -Identity $groupe -Members $login -ErrorAction Stop
        }

        $message = "Compte créé avec succès. Mot de passe temporaire : $motDePasse"
        Write-Host "[OK] $nomComplet ($login) créé." -ForegroundColor Green
    }
    catch {
        $statut  = "ECHEC"
        $message = $_.Exception.Message
        Write-Host "[ECHEC] $nomComplet ($login) : $message" -ForegroundColor Red
    }

    $resultats += [PSCustomObject]@{
        Date      = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Prenom    = $prenom
        Nom       = $nom
        Login     = $login
        Service   = $service
        Statut    = $statut
        Message   = $message
    }
}

$resultats | Export-Csv -Path $LogPath -NoTypeInformation -Encoding UTF8

Write-Host "`nTraitement terminé. $(($resultats | Where-Object Statut -eq 'OK').Count) compte(s) créé(s), $(($resultats | Where-Object Statut -eq 'ECHEC').Count) échec(s)."
Write-Host "Journal détaillé exporté vers : $LogPath"
