# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

## 주요 명령어

```bash
npm run dev       # 개발 서버 실행
npm run build     # 프로덕션 빌드
npm run start     # 프로덕션 서버 실행
npm run lint      # ESLint 실행
```

테스트 프레임워크는 현재 설정되어 있지 않습니다.

## 기술 스택

- **Next.js 16** — App Router 방식, RSC(React Server Components) 기본 활성화
- **React 19** — 서버 컴포넌트 우선, 클라이언트 컴포넌트는 `"use client"` 명시 필요
- **TypeScript 5** — strict 모드, `any` 타입 사용 금지
- **Tailwind CSS 4** — 전통적인 `tailwind.config.js` 없음, CSS 변수 기반 설계 토큰 사용
- **shadcn/ui** — Radix UI 위에 CVA(class-variance-authority) 패턴으로 구성된 컴포넌트

## 아키텍처

### 디렉토리 구조

```
app/          # Next.js App Router 라우트 및 레이아웃
components/
  ui/         # shadcn/ui 컴포넌트 (수동 편집 가능)
lib/
  utils.ts    # cn() 유틸리티 (clsx + tailwind-merge)
```

### 컴포넌트 패턴

UI 컴포넌트는 CVA + Radix UI `Slot` 패턴을 따릅니다.

```tsx
import { cva, type VariantProps } from "class-variance-authority"
import { Slot } from "@radix-ui/react-slot"
import { cn } from "@/lib/utils"

const buttonVariants = cva("기본-클래스", {
  variants: { variant: { default: "..." } },
  defaultVariants: { variant: "default" },
})

interface Props extends React.ComponentProps<"button">, VariantProps<typeof buttonVariants> {
  asChild?: boolean
}

export function Button({ asChild, variant, className, ...props }: Props) {
  const Comp = asChild ? Slot : "button"
  return <Comp className={cn(buttonVariants({ variant }), className)} {...props} />
}
```

### 스타일링

- 색상은 `app/globals.css`에 정의된 CSS 변수(`--background`, `--primary` 등)를 Tailwind 클래스로 참조
- okLCH 색 공간 사용 (`oklch(...)`)
- 다크모드는 `.dark` 클래스 셀렉터로 토글
- Tailwind 4에서는 임의값 작성 시 `bg-[--var-name]` 대신 `bg-(--var-name)` 문법 사용

### 경로 별칭

`@/*`는 프로젝트 루트에 매핑됩니다. `@/components`, `@/lib` 등으로 임포트하세요.

## shadcn/ui 컴포넌트 추가

```bash
npx shadcn@latest add <component-name>
```

컴포넌트는 `components/ui/`에 생성되며 직접 수정 가능합니다.
