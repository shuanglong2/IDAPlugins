param(
    [Parameter(Mandatory = $true)][string]$SourceRoot
)

$ErrorActionPreference = 'Stop'

function Convert-Newlines([string]$Text) {
    return ($Text -replace "`r`n", "`n" -replace "`r", "`n")
}

$cmakePath = Join-Path $SourceRoot 'src\HexRaysCodeXplorer\CMakeLists.txt'
$findPath = Join-Path $SourceRoot 'src\cmake\FindIdaSdk.cmake'
foreach ($p in @($cmakePath, $findPath)) {
    if (-not (Test-Path -LiteralPath $p)) { throw "missing $p" }
}

$cmakeText = Convert-Newlines (Get-Content -LiteralPath $cmakePath -Raw)
$fpicPattern = 'else\(\)\s*\n\s*set\(CMAKE_CXX_FLAGS \$\{CMAKE_CXX_FLAGS\} "-fPIC"\)'
$fpicReplacement = 'elseif(NOT WIN32)' + "`n" + ' set(CMAKE_CXX_FLAGS $${CMAKE_CXX_FLAGS} "-fPIC")'
if ($cmakeText -notmatch $fpicPattern) { throw 'CMakeLists.txt: -fPIC branch not found' }
$cmakeNew = [regex]::Replace($cmakeText, $fpicPattern, $fpicReplacement)
$cmakeNew = $cmakeNew.Replace(
    'add_ida_plugin(HexRaysCodeXplorer ',
    'add_ida_plugin(HexRaysCodeXplorer NOEA32 ')
$cmakeNew = $cmakeNew.Replace(
    'add_ida_library(HexRaysCodeXplorerLib ',
    'add_ida_library(HexRaysCodeXplorerLib NOEA32 ')
if ($cmakeNew -notmatch 'add_ida_plugin\(HexRaysCodeXplorer NOEA32') {
    throw 'CMakeLists.txt: NOEA32 was not applied'
}
if ($cmakeNew -notmatch 'project\(HexRaysCodeXplorer CXX\)') { throw 'CMakeLists.txt: project() not found' }
$cmakeNew = $cmakeNew.Replace(
    "project(HexRaysCodeXplorer CXX)`n",
    "project(HexRaysCodeXplorer CXX)`nadd_definitions(-D__MAKEDLL__)`n")
[System.IO.File]::WriteAllText($cmakePath, $cmakeNew.Replace("`n", "`r`n"))

$placePath = Join-Path $SourceRoot 'src\HexRaysCodeXplorer\reconstructed_place_t.h'
$placeText = Get-Content -LiteralPath $placePath -Raw
if ($placeText -notmatch 'ulong own_offset') { throw 'reconstructed_place_t.h: ulong own_offset not found' }
[System.IO.File]::WriteAllText($placePath, $placeText.Replace('ulong own_offset', 'uint32 own_offset'))

$findText = Convert-Newlines (Get-Content -LiteralPath $findPath -Raw)
$marker = '    set(ida_lib_dir ${IdaSdk_DIR}/lib/x64_win_vc_${target_bits})'
$inserted = @(
    '    set(ida_lib_dir ${IdaSdk_DIR}/lib/x64_win_vc_${target_bits})'
    '  elseif(EXISTS ${IdaSdk_DIR}/lib/x64_win_${target_bits})'
    '    set(ida_lib_dir ${IdaSdk_DIR}/lib/x64_win_${target_bits})'
) -join "`n"
if (-not $findText.Contains($marker)) { throw 'FindIdaSdk.cmake: vc lib line not found' }
$findNew = $findText.Replace($marker, $inserted)
$findNew = $findNew.Replace('if(NOT DEFINED (opt_NOEA32))', 'if(NOT opt_NOEA32)')
$findNew = $findNew.Replace('if(NOT DEFINED (opt_NOEA64))', 'if(NOT opt_NOEA64)')
if ($findNew -match 'DEFINED \(opt_NOEA') { throw 'FindIdaSdk.cmake: DEFINED checks remain' }
if (-not $findNew.Contains('lib/x64_win_${target_bits}')) { throw 'FindIdaSdk.cmake: 9.5 lib fallback missing' }
[System.IO.File]::WriteAllText($findPath, $findNew.Replace("`n", "`r`n"))
Write-Output 'CodeXplorer sources patched for the IDA 9.5 SDK layout'
