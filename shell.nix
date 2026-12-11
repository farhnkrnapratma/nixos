# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

(builtins.getFlake (toString ./.)).devShells.${builtins.currentSystem}.default
