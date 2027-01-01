#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/root/A00/Nested/Deeper" "$t/root/A01" "$t/root/A02" "$t/root/A03" "$t/root/A04" "$t/root/A05" "$t/root/Z99" "$t/outside"
printf 'sample' > "$t/root/A00/Nested/Deeper/file"
ln -s "$t/outside" "$t/root/Escape"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror host/spacemap_session.cpp tests/live_session_test.cpp -o "$t/session_test"
"$t/session_test" "$t/root"
mkdir "$t/recovery"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/root_recovery_test.cpp -o "$t/root_recovery_test"
"$t/root_recovery_test" "$t/recovery"
mkdir -p "$t/totals"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/allocated_totals_test.cpp -o "$t/totals_test"
"$t/totals_test" "$t/totals"
mkdir "$t/hardlinks"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/hardlink_totals_test.cpp -o "$t/hardlink_test"
"$t/hardlink_test" "$t/hardlinks"
mkdir "$t/identity"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/folder_identity_test.cpp -o "$t/identity_test"
"$t/identity_test" "$t/identity"
mkdir "$t/parent-page"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/parent_page_test.cpp -o "$t/parent_page_test"
"$t/parent_page_test" "$t/parent-page"
mkdir "$t/chart-layout"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/chart_layout_test.cpp -o "$t/chart_layout_test"
"$t/chart_layout_test" "$t/chart-layout"
iverilog -g2012 -s live_nav_tb -o "$t/nav.vvp" rtl/live_nav.sv tests/live_nav_tb.sv
vvp "$t/nav.vvp"

iverilog -g2012 -s live_nav_edges_tb -o "$t/nav-edges.vvp" rtl/live_nav.sv tests/live_nav_edges_tb.sv
vvp "$t/nav-edges.vvp"
