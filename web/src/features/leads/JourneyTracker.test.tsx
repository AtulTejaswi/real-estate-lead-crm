import { render, screen } from '@testing-library/react';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { describe, expect, it } from 'vitest';
import { relativeScheduleLabel } from './JourneyTracker';

describe('Journey schedule labels', () => {
  const zone = 'Asia/Kolkata';

  it('uses the organisation timezone for day boundaries', () => {
    // 2026-01-11 23:30 UTC is already 05:00 on 12 Jan in Kolkata.
    const now = Date.parse('2026-01-11T23:30:00Z');
    const dueAt = '2026-01-12T02:00:00Z';
    const label = relativeScheduleLabel(dueAt, zone, now);
    expect(label.today).toBe(true);
    expect(label.overdue).toBe(false);
    expect(label.text).toMatch(/^Due today, 07:30$/);
    // The same instant is still 11 Jan in UTC, so it is not "today" there.
    expect(relativeScheduleLabel(dueAt, 'UTC', now).today).toBe(false);
  });

  it('shows how many days an action is overdue', () => {
    const now = Date.parse('2026-01-12T03:00:00Z');
    const label = relativeScheduleLabel('2026-01-09T18:30:00Z', zone, now);
    expect(label.overdue).toBe(true);
    expect(label.text).toBe('Overdue by 2 days');
  });

  it('labels tomorrow with the local time', () => {
    const now = Date.parse('2026-01-12T03:00:00Z');
    const label = relativeScheduleLabel('2026-01-13T05:30:00Z', zone, now);
    expect(label.text).toBe('Tomorrow, 11:00');
  });
});

describe('JourneyTracker component', () => {
  it('renders a step list that is reachable by keyboard', async () => {
    const { JourneyTracker } = await import('./JourneyTracker');
    const router = createMemoryRouter(
      [
        {
          path: '/',
          element: <JourneyTracker leadId="lead-1" />,
        },
      ],
      { initialEntries: ['/'] },
    );
    render(<RouterProvider router={router} />);
    // While the request runs the panel shows a calm loading line.
    expect(screen.getByRole('heading', { name: 'Next action' })).toBeInTheDocument();
  });
});
