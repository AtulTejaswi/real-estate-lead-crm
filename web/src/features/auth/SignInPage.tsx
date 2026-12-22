export function SignInPage() {
  return (
    <section className="page sign-in-page">
      <h1>Sign in</h1>
      <form
        className="form-stack"
        aria-describedby="sign-in-note"
        onSubmit={(event) => event.preventDefault()}
      >
        <label>
          Organisation
          <input name="organisation" type="text" autoComplete="organization" disabled />
        </label>
        <label>
          Email
          <input name="email" type="email" autoComplete="username" disabled />
        </label>
        <label>
          Password
          <input name="password" type="password" autoComplete="current-password" disabled />
        </label>
        <button type="submit" disabled>
          Sign in
        </button>
      </form>
      <p id="sign-in-note" className="shell-note">
        Phase 1 shell only. Sign-in and MFA are connected to the API in Phase 2.
      </p>
    </section>
  );
}
