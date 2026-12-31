import { useEffect, useState } from 'react';
import {
  activateUser,
  deactivateUser,
  inviteUser,
  listTeams,
  listUsers,
  type RoleCode,
  type TeamView,
  type UserView,
} from '../../api/users';

export function UsersPage() {
  const [users, setUsers] = useState<UserView[]>([]);
  const [teams, setTeams] = useState<TeamView[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [showInvite, setShowInvite] = useState(false);
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [role, setRole] = useState<RoleCode>('AGENT');
  const [teamId, setTeamId] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [activationLink, setActivationLink] = useState<string | null>(null);
  const [deactivating, setDeactivating] = useState<UserView | null>(null);
  const [reassignTo, setReassignTo] = useState('');

  const refresh = async () => {
    try {
      const page = await listUsers();
      setUsers(page.items);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load users.');
    }
  };

  useEffect(() => {
    let active = true;
    listUsers()
      .then((page) => {
        if (active) {
          setUsers(page.items);
          setError(null);
        }
      })
      .catch((e: unknown) => {
        if (active) {
          setError(e instanceof Error ? e.message : 'Could not load users.');
        }
      });
    listTeams()
      .then((teamsList) => {
        if (active) {
          setTeams(teamsList);
        }
      })
      .catch(() => {
        if (active) {
          setTeams([]);
        }
      });
    return () => {
      active = false;
    };
  }, []);

  const handleInvite = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    setActivationLink(null);
    try {
      const created = await inviteUser({
        name,
        email,
        role,
        teamId: teamId || null,
      });
      setActivationLink(created.activationLink);
      setName('');
      setEmail('');
      setRole('AGENT');
      setTeamId('');
      setShowInvite(false);
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not invite the user.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleActivate = async (user: UserView) => {
    setError(null);
    try {
      await activateUser(user.id, user.version);
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not activate the user.');
    }
  };

  const handleDeactivate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!deactivating) return;
    setSubmitting(true);
    setError(null);
    try {
      await deactivateUser(deactivating.id, deactivating.version, reassignTo || null);
      setDeactivating(null);
      setReassignTo('');
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not deactivate the user.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page users-page">
      <h1>Users</h1>
      <p>
        <button type="button" onClick={() => setShowInvite((value) => !value)}>
          Invite user
        </button>
      </p>
      {showInvite ? (
        <form
          className="form-stack"
          onSubmit={(e) => {
            void handleInvite(e);
          }}
          aria-label="Invite user"
        >
          <label>
            Name
            <input name="name" value={name} onChange={(e) => setName(e.target.value)} required />
          </label>
          <label>
            Email
            <input
              name="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </label>
          <label>
            Role
            <select name="role" value={role} onChange={(e) => setRole(e.target.value as RoleCode)}>
              <option value="ADMIN">Admin</option>
              <option value="MANAGER">Manager</option>
              <option value="AGENT">Agent</option>
            </select>
          </label>
          <label>
            Team
            <select name="teamId" value={teamId} onChange={(e) => setTeamId(e.target.value)}>
              <option value="">No team</option>
              {teams.map((team) => (
                <option key={team.id} value={team.id}>
                  {team.name}
                </option>
              ))}
            </select>
          </label>
          <button type="submit" disabled={submitting}>
            {submitting ? 'Sending…' : 'Send invitation'}
          </button>
        </form>
      ) : null}
      {deactivating ? (
        <form
          className="form-stack"
          aria-label="Deactivate user"
          onSubmit={(e) => {
            void handleDeactivate(e);
          }}
        >
          <p>
            Deactivate <strong>{deactivating.name}</strong>. Their sessions end on the next request.
          </p>
          <label>
            Reassign open work to
            <select
              name="reassignToUserId"
              value={reassignTo}
              onChange={(e) => setReassignTo(e.target.value)}
            >
              <option value="">No reassignment</option>
              {users
                .filter(
                  (candidate) => candidate.status === 'ACTIVE' && candidate.id !== deactivating.id,
                )
                .map((candidate) => (
                  <option key={candidate.id} value={candidate.id}>
                    {candidate.name}
                  </option>
                ))}
            </select>
          </label>
          <button type="submit" disabled={submitting}>
            {submitting ? 'Deactivating…' : 'Confirm deactivate'}
          </button>
          <button type="button" onClick={() => setDeactivating(null)}>
            Cancel
          </button>
        </form>
      ) : null}
      {activationLink ? (
        <p role="status">
          Activation link: <code>{activationLink}</code>
        </p>
      ) : null}
      {error ? <p className="error-message">{error}</p> : null}
      <div className="table-scroll">
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Role</th>
              <th>Status</th>
              <th>Team</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {users.map((user) => (
              <tr key={user.id}>
                <td>{user.name}</td>
                <td>{user.email}</td>
                <td>{user.role}</td>
                <td>{user.status}</td>
                <td>{user.teamName ?? '—'}</td>
                <td>
                  {user.status === 'DEACTIVATED' ? (
                    <button
                      type="button"
                      onClick={() => {
                        void handleActivate(user);
                      }}
                    >
                      Activate
                    </button>
                  ) : null}
                  {user.status === 'ACTIVE' ? (
                    <button
                      type="button"
                      onClick={() => {
                        setDeactivating(user);
                        setReassignTo('');
                        setError(null);
                      }}
                    >
                      Deactivate
                    </button>
                  ) : null}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}
