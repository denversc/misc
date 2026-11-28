"""Calculates milestone dates (30/60/90 days and 4-12 months) from a given date."""

import argparse
from collections.abc import Sequence
import dataclasses
import datetime


def main() -> None:
  args = parse_args()

  print(f"Day 0: {format_date(args.date)}")

  for days in (30, 60, 90):
    target_date = args.date + datetime.timedelta(days=days)
    print(f"{days} days: {format_date(target_date)}")

  for months in range(4, 13):
    target_date = add_months(args.date, months)
    print(f"{months} months: {format_date(target_date)}")


@dataclasses.dataclass(frozen=True)
class ParsedArgs:
  """Parsed command-line arguments."""

  date: datetime.date


def parse_args(argv: Sequence[str] | None = None) -> ParsedArgs:
  """Parses command-line arguments."""
  parser = argparse.ArgumentParser(
    description=(
      "Print Day 0, 30/60/90 days, and 4-12 months after a given ISO date."
    )
  )
  parser.add_argument(
    "date",
    nargs="?",
    type=parse_iso_date,
    default=None,
    help="Base date in ISO 8601 format (YYYY-MM-DD). Defaults to today.",
  )
  namespace = parser.parse_args(argv)
  base_date = namespace.date if namespace.date is not None else datetime.date.today()
  return ParsedArgs(date=base_date)


def parse_iso_date(value: str) -> datetime.date:
  """Parses an ISO 8601 date string (YYYY-MM-DD)."""
  try:
    return datetime.date.fromisoformat(value)
  except ValueError as err:
    raise argparse.ArgumentTypeError(
      f"Invalid ISO date '{value}'; expected YYYY-MM-DD."
    ) from err


def add_months(base_date: datetime.date, months: int) -> datetime.date:
  """Returns the date `months` months after `base_date`, rolling over overflow days."""
  total_months = (base_date.year * 12 + (base_date.month - 1)) + months
  target_year, zero_based_month = divmod(total_months, 12)
  target_month = zero_based_month + 1
  return datetime.date(target_year, target_month, 1) + datetime.timedelta(
    days=base_date.day - 1
  )


def format_date(value: datetime.date) -> str:
  """Formats a date as 'MMM DD, YYYY' (e.g. 'Nov 28, 2026')."""
  return value.strftime("%b %d, %Y")


if __name__ == "__main__":
  main()
