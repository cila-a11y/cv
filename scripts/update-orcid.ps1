param(
    [string]$Orcid = "0000-0001-9897-8186"
)

$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path "data", "pages" | Out-Null

$headers = @{
    "Accept" = "application/vnd.orcid+json"
    "User-Agent" = "PowerShell academic CV updater"
}

$recordUrl = "https://pub.orcid.org/v3.0/$Orcid/record"
$worksUrl  = "https://pub.orcid.org/v3.0/$Orcid/works"

Write-Host "Reading public ORCID record: $Orcid"

try {
    $record = Invoke-RestMethod -Uri $recordUrl -Headers $headers
    $works  = Invoke-RestMethod -Uri $worksUrl  -Headers $headers
}
catch {
    Write-Host ""
    Write-Host "Could not read the ORCID public API." -ForegroundColor Yellow
    Write-Host "Please check the internet connection or the ORCID public record."
    Write-Host ""
    Write-Host $_
    throw
}

$record | ConvertTo-Json -Depth 100 | Out-File "data/orcid_record.json" -Encoding utf8
$works  | ConvertTo-Json -Depth 100 | Out-File "data/orcid_works.json"  -Encoding utf8

$rows = @()

foreach ($group in $works.group) {
    $summaries = @($group.'work-summary')

    if ($summaries.Count -eq 0) {
        continue
    }

    $summary = $summaries | Sort-Object -Property {
        $date = $_.'publication-date'

        $year = 0
        $month = 0
        $day = 0

        if ($date -and $date.year -and $date.year.value) {
            $year = [int]$date.year.value
        }

        if ($date -and $date.month -and $date.month.value) {
            $month = [int]$date.month.value
        }

        if ($date -and $date.day -and $date.day.value) {
            $day = [int]$date.day.value
        }

        "{0:D4}-{1:D2}-{2:D2}" -f $year, $month, $day
    } -Descending | Select-Object -First 1

    $doi = ""
    $url = ""

    if ($summary.'external-ids' -and $summary.'external-ids'.'external-id') {
        $ids = @($summary.'external-ids'.'external-id')
        $doiObj = $ids | Where-Object { $_.'external-id-type' -eq "doi" } | Select-Object -First 1

        if ($doiObj -and $doiObj.'external-id-value') {
            $doi = $doiObj.'external-id-value'
        }
    }

    if ($doi) {
        $url = "https://doi.org/$doi"
    }
    elseif ($summary.url -and $summary.url.value) {
        $url = $summary.url.value
    }

    $yearText = ""
    $typeText = ""
    $titleText = ""
    $journalText = ""

    if ($summary.'publication-date' -and $summary.'publication-date'.year -and $summary.'publication-date'.year.value) {
        $yearText = $summary.'publication-date'.year.value
    }

    if ($summary.type) {
        $typeText = $summary.type
    }

    if ($summary.title -and $summary.title.title -and $summary.title.title.value) {
        $titleText = $summary.title.title.value
    }

    if ($summary.'journal-title' -and $summary.'journal-title'.value) {
        $journalText = $summary.'journal-title'.value
    }

    if ($titleText) {
        $rows += [PSCustomObject]@{
            Year    = $yearText
            Type    = $typeText
            Title   = $titleText
            Journal = $journalText
            DOI     = $doi
            URL     = $url
        }
    }
}

$rows = $rows | Sort-Object `
    @{ Expression = { if ($_.Year -match '^\d+$') { [int]$_.Year } else { 0 } }; Descending = $true }, `
    Title

$rows | Export-Csv "data/publications_orcid.csv" -NoTypeInformation -Encoding utf8

function HtmlEncode([string]$s) {
    return [System.Net.WebUtility]::HtmlEncode($s)
}

$items = @()

foreach ($r in $rows) {
    $year = HtmlEncode $r.Year
    $title = HtmlEncode $r.Title
    $journal = HtmlEncode $r.Journal
    $type = HtmlEncode $r.Type
    $doi = HtmlEncode $r.DOI

    if ($r.URL) {
        $safeUrl = HtmlEncode $r.URL
        $titlePart = "<a href=""$safeUrl"">$title</a>"
    }
    else {
        $titlePart = $title
    }

    if ($journal) {
        $journalPart = " <em>$journal</em>."
    }
    else {
        $journalPart = ""
    }

    if ($doi) {
        $doiPart = " DOI: $doi."
    }
    else {
        $doiPart = ""
    }

    $items += "        <li><strong>$year</strong>. $titlePart.$journalPart$doiPart <span class=""pub-type"">$type</span></li>"
}

$generatedDate = Get-Date -Format "yyyy-MM-dd HH:mm"

$page = @"
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Publications | Cecília Castro</title>
  <meta name="description" content="Publication list generated from public ORCID metadata.">
  <link rel="stylesheet" href="../assets/css/styles.css">
</head>

<body>
  <main class="container">
    <p><a href="../index.html">Back to home</a></p>

    <h1>Publications</h1>

    <p>
      This page was generated from public ORCID metadata associated with
      ORCID iD $Orcid.
    </p>

    <p>
      Generated on: $generatedDate.
    </p>

    <ol class="pub-list">
$($items -join "`n")
    </ol>
  </main>
</body>
</html>
"@

$page | Out-File "pages/publications.html" -Encoding utf8

Write-Host ""
Write-Host "Generated files:"
Write-Host "  data/orcid_record.json"
Write-Host "  data/orcid_works.json"
Write-Host "  data/publications_orcid.csv"
Write-Host "  pages/publications.html"
Write-Host ""
Write-Host "Number of publication records exported:" $rows.Count