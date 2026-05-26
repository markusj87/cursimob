let workerEventsPublishedTotal = 0;
let workerJobsCompletedTotal = 0;
let workerJobsFailedTotal = 0;

/** Increments published worker run-event counter. */
export function recordWorkerEventsPublished(count = 1): void {
  workerEventsPublishedTotal += count;
}

/** Increments completed worker job counter. */
export function recordWorkerJobCompleted(): void {
  workerJobsCompletedTotal += 1;
}

/** Increments failed worker job counter. */
export function recordWorkerJobFailed(): void {
  workerJobsFailedTotal += 1;
}

/** Renders worker counters in Prometheus text exposition format. */
export function renderWorkerPrometheusMetrics(): string {
  return [
    "# HELP worker_run_events_published_total Run events published to Redis",
    "# TYPE worker_run_events_published_total counter",
    `worker_run_events_published_total ${workerEventsPublishedTotal}`,
    "# HELP worker_jobs_completed_total Completed BullMQ run jobs",
    "# TYPE worker_jobs_completed_total counter",
    `worker_jobs_completed_total ${workerJobsCompletedTotal}`,
    "# HELP worker_jobs_failed_total Failed BullMQ run jobs",
    "# TYPE worker_jobs_failed_total counter",
    `worker_jobs_failed_total ${workerJobsFailedTotal}`,
    "",
  ].join("\n");
}
