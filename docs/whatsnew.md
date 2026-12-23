2026-12-23
Improvement \ Records: render large lists as rows enter the viewport; configure a view's page size or continuous scrolling. Export explicitly selected rows, or all matching rows when none are selected, and choose a separator when copying codes.

Bugfix \ Trees: open records in a new tab using the table configured for their hierarchy level.

2026-12-21
Improvement \ History: open full record history and copy links from field history; follow record links from field information.

2026-12-20
Improvement \ View Configurator: analyze JSON fields using the current filters and sorting, sampling up to 1,000 records.

Improvement \ History: show clearer indicators and details for changed values throughout the list, record details, and history views.

Improvement \ Dates: copy timestamp details, including the raw value, from the tooltip.

2026-12-19
Improvement \ Filters: enable or disable the whole filter group while keeping its conditions, and use the value picker to build conditions.

Improvement \ Records: automatically size columns across pages, resize them by dragging, and restore automatic sizing by double-clicking. Keep record actions available when the split pane is collapsed.

Improvement \ Records: open table information in the server tables view and show field history only when the table has its own history.

2026-12-18
Feature \ Record details: connect form fields to their matching JSON keys on hover, including keys inside collapsed objects and in the JSON editor.

Improvement \ Filters: improve the filter builder and value picker for searching and selecting values.

2026-12-15
Improvement \ Records: download selected records in parts, with progress based on the selection.

2026-12-14
Improvement \ Trees: show descendant statistics for collapsed and expanded nodes, with an option to hide them.

2026-12-09
Feature \ Records: configure lookup fields that open a searchable, filterable record picker in create and edit forms.

2026-12-06
Improvement \ Filters: use relative dates based on today, with a configurable offset.

2026-12-02
Feature \ Views: find saved views that are not linked to the menu or referenced by another view, and delete selected candidates.

Improvement \ Filters: search distinct values on the server and load all unique values on demand when choosing a filter value.

2026-12-01
Bugfix \ Trees: load missing ancestors when opening a focused node outside the initial tree block.

2026-11-29
Feature \ View Configurator: set column colors and fonts, including conditional formatting rules.

2026-11-26
Improvement \ Global search: search by change period without entering a keyword, filter by table, and share the selected filters in the URL.

2026-11-21
Feature \ Network tools: run ping and traceroute through the API helper.

2026-11-20
Feature \ History: inspect individual field changes from record details and table cells, with previous values from history snapshots.

Improvement \ Search results: navigate with the up and down arrow keys and resize the record details pane.

2026-11-18
Feature \ Records: support composite primary keys for record identity, selection, navigation, and history; see the Demo table for an example.

2026-11-16
Deployment \ Docker: add a prebuilt single-container image on Docker Hub at `voronczoff/postgresto`, for amd64 and arm64.

Improvement \ Database Info: open saved snapshots as JSON.

2026-11-15
Improvement \ Database Info: show totals for filtered results.

2026-11-14
Feature \ Records: import CSV, Excel, and JSON files; export records as CSV, Excel, JSON, or SQL; and download large exports in parts. Copy selected codes, invert the selection, and track import and export progress.

Improvement \ Records: choose a row limit and count records.

2026-11-13
Improvement \ Filters: add list and regular-expression conditions.

2026-11-11
Improvement \ Records: keep the details pane visible while navigating records and switching tables.

2026-11-10
Improvement \ Records: highlight field changes in record history while navigating between records.

2026-11-09
Improvement \ Search: match multiple words independently in quick search.

2026-11-07
Feature \ View Configurator: format number columns with masks for grouping, decimal precision, percentages, and scientific notation; format dates and timestamps with custom masks, including fractional seconds and timezone offsets. Timezone-less timestamps are treated as UTC. Set per-column alignment; new fields use type-aware alignment and the existing default colors.

Improvement \ Records: click a row to open its details beside the list. Resize list, tree, and detail panes with pointer or touch input, with a clearer outline around the open record.

Feature \ Data tables: add menu entries and Default views for 22 reference and product tables, including currencies, filter and launch types, product generations, platforms, sales segments, and related dictionaries.

2026-11-06
Feature \ History: add a Default view for Product Pack Type history.

Improvement \ Events: refresh the Default view to expose Module and Data and improve the visible field order and widths.

2026-11-05
Improvement \ Records: keep record details beside the list while browsing, with the selected row highlighted; move list actions and search into the shared top bar, with scroll controls when the toolbar is too wide.

Feature \ Records search: use one search field for quick search, filtering, excluding matches, and global search, with searchable history.

2026-11-03
Improvement \ DB Info: clearer navigation tabs and table headers with improved contrast.

2026-11-02
Feature \ Environments: open the environment menu from the environment label to switch between configured environments.

2026-11-01
Feature \ Records: open record details beside the list, navigate between records on the current page, and keep the selected row in view.

2026-10-24
Improvement \ Records Comparator: compare across tables with two-line headers (table + id), column filters that stay visible when nothing matches, resizable columns and rows, and concise delta labels (Earlier, Later, Higher, Lower, Changed, Same) with green highlighting for matching values.

2026-10-18
Feature \ History: browse a table’s audit snapshots in a standard list, open individual snapshots, and restore a snapshot or multiple deleted records.

2026-10-18
Feature \ Records: open the history for selected records and follow record links directly from list cells.

2026-10-15
Feature \ Records: compare two or more selected records side by side; fields that differ from the first selected record are highlighted.

2026-10-10
Feature \ Records: filter from a selected cell using an operator suited to that field’s type.

2026-10-08
Feature \ DB Info: save snapshots of database reports, label and pin snapshots, and revisit them later.

2026-10-05
Feature \ Search: configure which tables are indexed, enable or disable search per table, and refresh indexes with a progress report.

2026-10-05
Feature \ Search results: narrow matches by schema and indexed date range.

2026-10-05
Feature \ Records: use **RAW** to browse a table’s PostgREST fields without the saved view’s field mappings.

2026-10-05
Feature \ Authentication: inspect the signed-in user’s token claims and OIDC discovery, UserInfo, and JWKS responses.

2026-10-04
Improvement \ Trees: two types in View Configurator — **Recursive** (parent pointer, variable depth; Demo Tree) and **Fixed Levels** (was “Fetch per level”). Both need one table/view with all tree columns. See [Trees](framework-tables.md#trees).

2026-10-02
Feature \ Trees: client-only auto fields `Level` / `Path` (show/hide + sort in Field Mapping); footer level counts click to keep branches deep enough (scoped to selected subtree, or whole tree if none selected); hold a count to select/unselect that level, hold longer to select/unselect recursively down. See [Trees](framework-tables.md#trees).

2026-09-26
Bugfix \ History: changing a record’s primary key logs DELETE of the old id and CREATE of the new id (instead of UPDATE, and instead of skipping when only the id changed).

2026-09-26
Bugfix \ Search index: primary-key changes remove the old search id and upsert the new one.
