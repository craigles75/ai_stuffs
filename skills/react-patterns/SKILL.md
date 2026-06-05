---
name: react-patterns
description: Craig's React/TypeScript patterns for games-i-play including layered architecture (engine/hooks/components), JSDoc with @fileoverview, typed props interfaces, React.memo, cn() utility for Tailwind, and Jest testing conventions. Use when writing React components, hooks, or game engines.
---

# Craig's React/TypeScript Patterns

Apply these patterns when writing React components, hooks, engines, or tests in this monorepo.

## Layered Architecture

All game libraries follow a consistent layered structure:

```
libs/games/<game-name>/src/
├── engine/           # Pure TypeScript game logic (no React)
│   ├── GameEngine.ts
│   ├── GameEngine.spec.ts
│   └── HelperModules.ts
├── hooks/            # React state management (bridges engine to components)
│   └── useGame.ts
├── components/       # React UI components
│   ├── Grid.tsx
│   └── Cell.tsx
├── types/            # TypeScript type definitions
│   └── index.ts
├── data/             # Static data (word lists, configs)
└── index.ts          # Public exports
```

**Flow**: User interaction → Component calls hook action → Hook dispatches to engine → Engine updates state → Hook updates React state → Component re-renders

## File Header Comments

Use JSDoc `@fileoverview` for every file:

```typescript
/**
 * @fileoverview WordleGrid - Main grid component for Wordle
 * @module @games-i-play/wordle/components
 */
```

## Type Definitions

Define types in `types/index.ts`, extending from `@games-i-play/game-core`:

```typescript
import { GameState, GameConfig } from '@games-i-play/game-core';

/**
 * Letter state after evaluation
 */
export type LetterState = 'correct' | 'present' | 'absent' | 'empty';

/**
 * Wordle game state
 */
export interface WordleGameState extends GameState {
  targetWord: string;
  guesses: string[];
  currentGuess: string;
  isWon: boolean;
  isLost: boolean;
}
```

## Component Props Interfaces

Define props interfaces with JSDoc above each property:

```typescript
/**
 * Props for WordleGrid component
 */
export interface WordleGridProps {
  /**
   * Array of submitted guesses
   */
  guesses: string[];
  /**
   * Current guess being typed (not yet submitted)
   */
  currentGuess: string;
  /**
   * Handler when a cell is clicked
   */
  onCellClick?: (index: number) => void;
  /**
   * Additional className
   */
  className?: string;
}
```

## React Components

Use `React.memo` with named exports and `displayName`:

```typescript
export const WordleGrid = React.memo<WordleGridProps>(
  ({
    guesses,
    currentGuess,
    className,
  }) => {
    // Component logic...

    return (
      <div
        className={cn(
          'flex flex-col gap-1.5 md:gap-2',
          'w-full max-w-sm mx-auto',
          className
        )}
        role="region"
        aria-label="Wordle game grid"
      >
        {/* ... */}
      </div>
    );
  }
);

WordleGrid.displayName = 'WordleGrid';
```

## Tailwind CSS with cn() Utility

Always use `cn()` from `@games-i-play/ui-components` for class merging:

```typescript
import { cn } from '@games-i-play/ui-components';

// Conditional classes
<div className={cn(
  'base-classes',
  isActive && 'active-classes',
  isSelected && 'selected-classes',
  className  // Allow override from props
)} />
```

## Custom Hooks

Return typed objects with explicit interface:

````typescript
/**
 * Return type for useWordleGame hook
 */
export interface UseWordleGameReturn {
  // State
  gameState: WordleGameState;
  currentGuess: string;
  isWon: boolean;

  // Actions
  updateCurrentGuess: (letter: string) => void;
  submitGuess: () => string | null;
  newGame: (mode?: WordleMode) => void;
}

/**
 * Main game state management hook for Wordle
 *
 * @param initialMode - Starting game mode
 * @returns Game state and action handlers
 *
 * @example
 * ```tsx
 * function WordleGame() {
 *   const { currentGuess, submitGuess } = useWordleGame('daily');
 *   return <WordleGrid currentGuess={currentGuess} />;
 * }
 * ```
 */
export function useWordleGame(initialMode: WordleMode = 'practice'): UseWordleGameReturn {
  // Use ref for engine (stable reference)
  const engineRef = useRef<WordleGameEngine | null>(null);

  if (!engineRef.current) {
    engineRef.current = new WordleGameEngine({ mode: initialMode });
  }

  // Force re-render pattern
  const [, forceUpdate] = useState({});
  const triggerUpdate = useCallback(() => forceUpdate({}), []);

  // Wrap engine methods with useCallback
  const submitGuess = useCallback((): string | null => {
    const error = engineRef.current!.submitGuess();
    triggerUpdate();
    return error;
  }, [triggerUpdate]);

  // Return memoized object
  return useMemo(
    () => ({
      gameState: engineRef.current!.getState(),
      currentGuess,
      submitGuess,
      // ...
    }),
    [
      /* deps */
    ]
  );
}
````

## Game Engines

Pure TypeScript classes with no React dependencies:

```typescript
/**
 * Wordle Game Engine
 * Handles all game logic for the Wordle word-guessing game
 */
export class WordleGameEngine {
  protected state: WordleGameState;
  protected config: WordleGameConfig;

  constructor(config: WordleGameConfig) {
    this.config = config;
    this.state = this.initializeState(config);
  }

  protected initializeState(config: WordleGameConfig): WordleGameState {
    return {
      id: config.id || this.generateGameId(),
      status: GameStatus.PLAYING,
      // ...
    };
  }

  /**
   * Updates the current guess
   * @param letter - The letter to add
   */
  updateCurrentGuess(letter: string): void {
    if (this.state.status !== GameStatus.PLAYING) {
      return; // Guard clauses first
    }
    // ... logic
  }

  /**
   * Gets the current game state
   */
  getState(): WordleGameState {
    return { ...this.state }; // Return copy, not reference
  }
}
```

## Testing Patterns

### Engine Tests (Jest)

```typescript
describe('WordleGameEngine', () => {
  let engine: WordleGameEngine;
  let config: WordleGameConfig;

  beforeEach(() => {
    config = {
      id: 'test-game',
      mode: 'practice',
      maxGuesses: 6,
    };
    engine = new WordleGameEngine(config);
  });

  describe('initialization', () => {
    it('should initialize with correct default state', () => {
      const state = engine.getState();
      expect(state.status).toBe('playing');
      expect(state.guesses).toEqual([]);
    });
  });

  describe('updateCurrentGuess', () => {
    it('should add a letter to current guess', () => {
      engine.updateCurrentGuess('a');
      expect(engine.getState().currentGuess).toBe('a');
    });

    it('should not update when game is completed', () => {
      // Force state for testing edge cases
      (engine as any).state = {
        ...engine.getState(),
        status: 'completed',
      };

      engine.updateCurrentGuess('a');
      expect(engine.getState().currentGuess).toBe('');
    });
  });
});
```

Test naming: `describe('<method>')` with `it('should <expected behavior>')`

### Component Tests (React Testing Library)

```typescript
import { render, screen, fireEvent } from '@testing-library/react';
import { WordleGrid } from './WordleGrid';

describe('WordleGrid', () => {
  const defaultProps = {
    guesses: [],
    currentGuess: '',
    guessResults: [],
    gameStatus: 'active' as const,
  };

  it('should render empty grid', () => {
    render(<WordleGrid {...defaultProps} />);
    expect(screen.getByRole('region')).toBeInTheDocument();
  });

  it('should call onCellClick when cell is clicked', () => {
    const onCellClick = jest.fn();
    render(<WordleGrid {...defaultProps} onCellClick={onCellClick} />);

    fireEvent.click(screen.getByRole('button', { name: /cell/i }));
    expect(onCellClick).toHaveBeenCalledWith(0);
  });
});
```

## Accessibility

Include ARIA attributes on interactive elements:

```typescript
<div
  role="region"
  aria-label="Wordle game grid"
>
  <button
    role="button"
    tabIndex={0}
    aria-label={`Select cell ${letter || 'empty'}`}
  />
</div>
```

## Import Organization

```typescript
/**
 * @fileoverview Component description
 */

// React imports
import * as React from 'react';
import { useState, useCallback, useMemo } from 'react';

// Third-party imports
import { motion, AnimatePresence } from 'framer-motion';

// Monorepo imports
import { cn } from '@games-i-play/ui-components';
import { GameStatus } from '@games-i-play/game-core';

// Local imports
import { WordleRow } from './WordleRow';
import type { GuessResult } from '../types';
```

## Monorepo Conventions

- Import shared code via `@games-i-play/<library>` aliases
- Games depend on shared libraries, never on other games
- Add new libraries to `tsconfig.base.json` paths and `commitlint.config.js` scopes
- Add game UI paths to `ui-demo/tailwind.config.js` content array
