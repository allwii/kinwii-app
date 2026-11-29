import { CheckIcon } from "./Icons";

/**
 * What Kinwii does, at a glance: today's page (focus tasks, two done, the
 * evening reflection) floating over the goal it serves.
 */
export function TodayArt({
  labels,
}: {
  labels: { today: string; tasks: [string, string, string]; reflected: string; goal: string };
}) {
  return (
    <div className="art" aria-hidden="true">
      <div className="art-goal">
        <span className="art-flag" />
        <span>{labels.goal}</span>
      </div>
      <div className="art-card">
        <p className="art-title">{labels.today}</p>
        <ul>
          {labels.tasks.map((task, i) => (
            <li key={task} data-done={i < 2 ? "" : undefined}>
              <span className="art-box">{i < 2 ? <CheckIcon /> : null}</span>
              <span>{task}</span>
            </li>
          ))}
        </ul>
        <span className="art-pill">
          <CheckIcon />
          {labels.reflected}
        </span>
      </div>
      <svg className="art-spark" viewBox="0 0 24 24" width="22" height="22">
        <path d="M12 2 13.9 9.1 21 11 13.9 12.9 12 20 10.1 12.9 3 11 10.1 9.1 12 2Z" fill="currentColor" />
      </svg>
    </div>
  );
}
