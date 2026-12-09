import type { CalendarDate, DateInput } from "./types.js";

const ISO_DATE_RE = /^(\d{4})-(\d{2})-(\d{2})$/;

function assertValidCalendarDate(year: number, month: number, day: number): CalendarDate {
  if (
    !Number.isInteger(year) ||
    !Number.isInteger(month) ||
    !Number.isInteger(day) ||
    month < 1 ||
    month > 12 ||
    day < 1 ||
    day > 31
  ) {
    throw new RangeError(`Invalid calendar date: ${year}-${month}-${day}`);
  }
  const probe = new Date(Date.UTC(year, month - 1, day));
  if (
    probe.getUTCFullYear() !== year ||
    probe.getUTCMonth() + 1 !== month ||
    probe.getUTCDate() !== day
  ) {
    throw new RangeError(`Non-existent calendar date: ${year}-${month}-${day}`);
  }
  return { year, month, day };
}

/** Validate that an IANA timezone identifier is supported by Intl.DateTimeFormat. */
export function assertValidTimezone(timezone: string): void {
  if (!timezone || typeof timezone !== "string") {
    throw new RangeError("Location timezone must be a non-empty IANA timezone string");
  }
  // Throws RangeError if timezone is invalid.
  new Intl.DateTimeFormat("en-US", { timeZone: timezone });
}

/**
 * Normalize a DateInput (CalendarDate, 'YYYY-MM-DD', or JS Date interpreted in `timezone`)
 * into a validated CalendarDate.
 */
export function resolveCalendarDate(input: DateInput, timezone: string): CalendarDate {
  assertValidTimezone(timezone);

  if (typeof input === "string") {
    const match = ISO_DATE_RE.exec(input.trim());
    if (!match) {
      throw new RangeError(`Expected YYYY-MM-DD date string, got "${input}"`);
    }
    return assertValidCalendarDate(Number(match[1]), Number(match[2]), Number(match[3]));
  }

  if (input instanceof Date) {
    if (!Number.isFinite(input.getTime())) {
      throw new RangeError("Invalid Date instance");
    }
    const parts = new Intl.DateTimeFormat("en-CA", {
      timeZone: timezone,
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
    }).formatToParts(input);
    const byType = Object.fromEntries(parts.map((p) => [p.type, p.value]));
    return assertValidCalendarDate(
      Number(byType.year),
      Number(byType.month),
      Number(byType.day),
    );
  }

  if (typeof input === "object" && input !== null) {
    return assertValidCalendarDate(input.year, input.month, input.day);
  }

  throw new TypeError("Unsupported date input");
}

/** Format an instant as 'H:MM AM/PM' in `timezone`, or 'N/A' when null. */
export function formatTime12h(date: Date | null, timezone: string): string {
  if (date === null) {
    return "N/A";
  }
  assertValidTimezone(timezone);
  const formatted = new Intl.DateTimeFormat("en-US", {
    timeZone: timezone,
    hour: "numeric",
    minute: "2-digit",
    hour12: true,
  }).format(date);
  return formatted.replace(/\s+/g, " ").trim();
}

/** Format an instant as 'HH:MM' or 'HH:MM:SS' (24-hour) in `timezone`, or 'N/A' when null. */
export function formatTime24h(
  date: Date | null,
  timezone: string,
  includeSeconds = false,
): string {
  if (date === null) {
    return "N/A";
  }
  assertValidTimezone(timezone);
  const parts = new Intl.DateTimeFormat("en-GB", {
    timeZone: timezone,
    hour: "2-digit",
    minute: "2-digit",
    second: includeSeconds ? "2-digit" : undefined,
    hourCycle: "h23",
  }).formatToParts(date);
  const byType = Object.fromEntries(parts.map((p) => [p.type, p.value]));
  return includeSeconds
    ? `${byType.hour}:${byType.minute}:${byType.second}`
    : `${byType.hour}:${byType.minute}`;
}

/** Format a duration in milliseconds rounded to the nearest second as 'MM:SS min.'. */
export function formatDurationMmSs(ms: number | null): string {
  if (ms === null || !Number.isFinite(ms)) {
    return "N/A";
  }
  const totalSeconds = Math.round(ms / 1000);
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  return `${minutes}:${String(seconds).padStart(2, "0")} min.`;
}
