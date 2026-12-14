# Habits data

Drift tables (`habits`, `check_ins` with cascade delete), row/domain
mappers, and `DriftHabitRepository` implementing the domain contract.
Check-in rows are deleted when their count returns to zero.
