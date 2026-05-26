let httpRequestsTotal = 0;
let httpErrorsTotal = 0;

/** Increments the total HTTP request counter. */
export function recordHttpRequest(): void {
  httpRequestsTotal += 1;
}

/** Increments the HTTP 5xx error counter. */
export function recordHttpError(): void {
  httpErrorsTotal += 1;
}

/** Renders counters in Prometheus text exposition format. */
export function renderPrometheusMetrics(): string {
  return [
    "# HELP http_requests_total Total HTTP requests handled by the API",
    "# TYPE http_requests_total counter",
    `http_requests_total ${httpRequestsTotal}`,
    "# HELP http_errors_total Total HTTP 5xx responses",
    "# TYPE http_errors_total counter",
    `http_errors_total ${httpErrorsTotal}`,
    "",
  ].join("\n");
}
