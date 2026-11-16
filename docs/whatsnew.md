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
