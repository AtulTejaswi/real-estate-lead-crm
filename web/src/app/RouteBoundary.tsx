import { Component, type ReactNode } from 'react';

interface RouteBoundaryProps {
  children: ReactNode;
  resetKey: string;
}

interface RouteBoundaryState {
  hasError: boolean;
}

/** Keeps a failed lazy chunk or render from blanking the whole app shell. */
export class RouteBoundary extends Component<RouteBoundaryProps, RouteBoundaryState> {
  state: RouteBoundaryState = { hasError: false };

  static getDerivedStateFromError(): RouteBoundaryState {
    return { hasError: true };
  }

  componentDidUpdate(previous: RouteBoundaryProps) {
    if (previous.resetKey !== this.props.resetKey && this.state.hasError) {
      this.setState({ hasError: false });
    }
  }

  render() {
    if (this.state.hasError) {
      return (
        <div className="route-error" role="alert">
          <h2>This page could not be loaded</h2>
          <p>Check your connection and try again.</p>
          <button
            type="button"
            className="btn btn-primary btn-sm"
            onClick={() => window.location.reload()}
          >
            Reload page
          </button>
        </div>
      );
    }
    return this.props.children;
  }
}
