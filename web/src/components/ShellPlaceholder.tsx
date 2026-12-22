export function ShellPlaceholder({
  title,
  phase,
  description,
}: {
  title: string;
  phase: string;
  description: string;
}) {
  return (
    <section className="page">
      <h1>{title}</h1>
      <p>{description}</p>
      <p className="shell-note">
        Phase 1 shell only. This screen is built in {phase}. It shows no data and changes nothing.
      </p>
    </section>
  );
}
