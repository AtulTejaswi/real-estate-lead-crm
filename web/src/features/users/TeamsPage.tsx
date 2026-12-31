import { useEffect, useState } from 'react';
import { createTeam, deleteTeam, listTeams, renameTeam, type TeamView } from '../../api/users';

function TeamRow({ team, onChanged }: { team: TeamView; onChanged: () => Promise<void> }) {
  const [name, setName] = useState(team.name);
  const [error, setError] = useState<string | null>(null);

  const handleRename = async () => {
    setError(null);
    try {
      await renameTeam(team.id, name);
      await onChanged();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not rename the team.');
    }
  };

  const handleDelete = async () => {
    setError(null);
    try {
      await deleteTeam(team.id);
      await onChanged();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not delete the team.');
    }
  };

  return (
    <tr>
      <td>
        <input
          aria-label={`Team name ${team.name}`}
          value={name}
          onChange={(e) => setName(e.target.value)}
        />
      </td>
      <td>{team.memberCount}</td>
      <td>
        <button
          type="button"
          onClick={() => {
            void handleRename();
          }}
        >
          Rename
        </button>{' '}
        <button
          type="button"
          onClick={() => {
            void handleDelete();
          }}
        >
          Delete
        </button>
      </td>
      <td>{error ? <span className="error-message">{error}</span> : null}</td>
    </tr>
  );
}

export function TeamsPage() {
  const [teams, setTeams] = useState<TeamView[]>([]);
  const [name, setName] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const refresh = async () => {
    try {
      setTeams(await listTeams());
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load teams.');
    }
  };

  useEffect(() => {
    let active = true;
    listTeams()
      .then((teamsList) => {
        if (active) {
          setTeams(teamsList);
          setError(null);
        }
      })
      .catch((e: unknown) => {
        if (active) {
          setError(e instanceof Error ? e.message : 'Could not load teams.');
        }
      });
    return () => {
      active = false;
    };
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    try {
      await createTeam(name);
      setName('');
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not create the team.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page teams-page">
      <h1>Teams</h1>
      <form
        className="form-stack"
        onSubmit={(e) => {
          void handleCreate(e);
        }}
        aria-label="Create team"
      >
        <label>
          Team name
          <input name="name" value={name} onChange={(e) => setName(e.target.value)} required />
        </label>
        <button type="submit" disabled={submitting}>
          {submitting ? 'Creating…' : 'Create team'}
        </button>
      </form>
      {error ? <p className="error-message">{error}</p> : null}
      <div className="table-scroll">
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Members</th>
              <th>Actions</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {teams.map((team) => (
              <TeamRow key={team.id} team={team} onChanged={refresh} />
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}
