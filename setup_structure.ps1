# setup_structure.ps1
$ErrorActionPreference = "Stop"

if (-not (Test-Path "lib")) {
    New-Item -ItemType Directory -Path "lib" | Out-Null
}

$files = @(
    "lib/main.dart",

    # Core
    "lib/core/breakpoints.dart",
    "lib/core/router.dart",

    # Data
    "lib/data/seed_data.dart",

    # Models
    "lib/models/region.dart",
    "lib/models/dish.dart",
    "lib/models/chef.dart",
    "lib/models/dish_query.dart",
    "lib/models/chef_query.dart",
    "lib/models/page_result.dart",

    # Repositories
    "lib/repositories/dish_repository.dart",
    "lib/repositories/in_memory_dish_repository.dart",
    "lib/repositories/chef_repository.dart",
    "lib/repositories/in_memory_chef_repository.dart",

    # State
    "lib/state/load_status.dart",
    "lib/state/dish_list_notifier.dart",
    "lib/state/chef_list_notifier.dart",

    # Widgets
    "lib/widgets/app_scaffold.dart",
    "lib/widgets/entity_table.dart",
    "lib/widgets/pagination_bar.dart",
    "lib/widgets/debounced_search_field.dart",
    "lib/widgets/state_views.dart",

    # Screens
    "lib/screens/dishes/dish_list_screen.dart",
    "lib/screens/dishes/dish_detail_screen.dart",
    "lib/screens/chefs/chef_list_screen.dart",
    "lib/screens/chefs/chef_detail_screen.dart"
)

foreach ($file in $files) {
    $dir = Split-Path -Path $file -Parent
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "[DIR]  Created: $dir" -ForegroundColor Cyan
    }

    if (-not (Test-Path $file)) {
        New-Item -ItemType File -Path $file -Force | Out-Null
        Write-Host "[FILE] Created: $file" -ForegroundColor Green
    } else {
        Write-Host "[SKIP] Exists:  $file" -ForegroundColor DarkGray
    }
}

Write-Host "`nDone! Structure for bamboo_forest is ready." -ForegroundColor Yellow