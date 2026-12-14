# macOS 개발 환경 설정

이 저장소는 macOS에서 개발 환경을 빠르게 설정하기 위한 스크립트와 설정 파일을 제공합니다.

## 목차
- [주요 기능](#주요-기능)
- [설치 전 준비사항](#설치-전-준비사항)
- [설치 방법](#설치-방법)
- [zsh 설정](#zsh-설정)
- [Neovim 설정](#neovim-설정-013-기반)
- [주요 플러그인 사용법](#주요-플러그인-사용법)
- [설정 커스터마이징](#설정-커스터마이징)
- [iTerm2 설정](#iterm2-설정)
- [Ghostty 설정](#ghostty-설정)
- [herdr 설정](#herdr-설정)
- [문제 해결](#문제-해결)
- [디렉토리 구조](#디렉토리-구조)
- [라이선스](#라이선스)

## 주요 기능

- zsh 설정 (prezto runcoms — 저장소가 원본을 보유)
- Neovim 설정 (플러그인, 테마, 한글 입력 지원 등)
- Ghostty 설정 (iTerm2 프로파일에서 이식한 터미널 설정)
- herdr 설정 (터미널 워크스페이스 키바인딩)
- 개발 도구 설정 (SBT, Scala, Java 등)
- 유용한 유틸리티 스크립트

## 설치 전 준비사항

### 필수 폰트 설치

```bash
# 기본 폰트 · Nerd Font 아이콘 (https://www.nerdfonts.com)
brew install --cask font-meslo-lg-nerd-font

# 한글 폴백 (https://github.com/naver/d2codingfont)
brew install --cask font-d2coding
```

`brew tap homebrew/cask-fonts`는 필요 없습니다 — `font-*` cask는 `homebrew/cask` 본체에 통합됐습니다.

Ghostty와 [Cursor](#vscode) 양쪽이 같은 조합을 씁니다.
두 폰트 모두 `./install`이 시작할 때 확인하고, 없으면 위 명령을 안내합니다(설치를 대신 해 주지는 않습니다).
없어도 Ghostty는 오류 없이 뜨고 조용히 다른 폰트로 폴백하므로 — 아이콘은 두부(□), 한글은 `PCMyungjo` 명조체 — 증상만 보고는 원인을 알기 어렵습니다.
한글이 왜 두 벌인지는 [한글 폰트를 두 벌 지정하는 이유](#한글-폰트를-두-벌-지정하는-이유)를 보세요.

### 한글 입력 지원 도구 설치

```bash
# macism 설치 (한글 입력 전환 도구)
brew tap laishulu/homebrew
brew install macism
```

macism은 Neovim에서 한글 입력 시 모드 전환을 자동으로 관리해주는 도구입니다.
이 도구를 설치하면 노멀 모드로 전환 시 자동으로 영문 입력으로 전환됩니다.

#### macism 권한 설정

macism을 처음 사용할 때 macOS에서 접근성 권한이 필요합니다:

1. macism을 한 번 실행해봅니다: `macism com.apple.keylayout.ABC`
2. 시스템 환경설정 > 개인 정보 보호 및 보안 > 개인 정보 보호 > 손쉬운 사용에서 터미널(또는 사용 중인 앱)에 권한을 부여합니다.
3. 키보드 단축키 설정에서 "이전 입력 소스 선택" 단축키가 활성화되어 있는지 확인합니다.
   - 시스템 환경설정 > 키보드 > 단축키 > 입력 소스

### 기본 도구 설치

#### Zsh 프레임워크 설치

```bash
# zprezto 설치 (https://github.com/sorin-ionescu/prezto)
git clone --recursive https://github.com/sorin-ionescu/prezto.git "${ZDOTDIR:-$HOME}/.zprezto"
```

#### 패키지 관리자 및 개발 도구

```bash
# Homebrew 설치
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# SDKMAN 설치
curl -s "https://get.sdkman.io" | bash

# Node.js 관련 도구
brew install node
brew install nvm
brew install yarn

# 텍스트 에디터
brew install vim
brew install neovim

# 검색 도구
brew install ag  # The Silver Searcher
brew install ripgrep  # rg

# Rust 툴체인 — Neovim의 FFF 플러그인이 설치될 때 `cargo +stable`로 빌드한다
brew install rustup
rustup default stable

# 셸 도구 — zsh/.zshrc가 이들을 참조한다. 없으면 조용히 기능만 빠진다
brew install zoxide   # 디렉토리 점프 (z, zi, j). 없으면 세 명령 전부 사라짐
brew install fzf      # ^R 히스토리 퍼지 검색, ^T 파일 선택, alt+c cd, zoxide의 zi

# Java / JVM 도구 (JDK는 brew가 아니라 SDKMAN으로 — 아래 "Java 개발 도구" 참고)
brew install google-java-format
brew install checkstyle

# Scala 도구
brew install coursier/formulas/coursier
coursier install scalafix
```

#### Java 개발 도구

이 저장소의 Neovim 설정은 Java 파일에서 Metals를 LSP로 사용하며, Java 포매팅은 `google-java-format`으로 표준화되어 있습니다.
Java 들여쓰기는 2칸(`shiftwidth=2`, `softtabstop=2`, `tabstop=2`, `expandtab=true`)으로 맞추고, Java 린트는 `./install` 시 홈 디렉토리에 설치되는 `~/.custom_java_checks.xml`을 사용하는 `checkstyle` 기준으로 실행합니다.
Java 포매팅은 `google-java-format` 경로가 준비되지 않으면 즉시 실패하도록 두고, Java에서 Metals 포매팅으로 자동 fallback 하지는 않습니다.

**JDK는 SDKMAN으로 관리합니다.** `JAVA_HOME`은 SDKMAN이 셸 시작 시 설정하므로 직접 export할 필요가 없습니다.

```bash
sdk install java 21.0.1-tem   # 또는 원하는 버전
sdk default java 21.0.1-tem

# 확인
java -version
echo $JAVA_HOME    # ~/.sdkman/candidates/java/current
```

> **`/usr/libexec/java_home`을 쓰지 마세요.** 이전 문서는
> `export JAVA_HOME=$(/usr/libexec/java_home -v 17)`을 안내했는데, 이 방식은
> macOS에 **시스템 등록된** JDK가 있을 때만 동작합니다. SDKMAN으로 설치한 JDK는
> `/Library/Java/JavaVirtualMachines`에 등록되지 않으므로 `java_home`이 아무것도
> 찾지 못하고 `JAVA_HOME`이 **빈 값**이 됩니다. 그러면 `java`도 함께 죽습니다.
>
> ```bash
> $ /usr/libexec/java_home -V
> Unable to locate a Java Runtime.
> ```

`java`가 PATH상으로는 `/usr/bin/java`(macOS 스텁)로 해석되지만, 이 스텁은 `JAVA_HOME`이
가리키는 JVM을 실행합니다. 실측으로 확인했습니다 — `JAVA_HOME`을 SDKMAN의 17 / 21 / 25로
바꾸면 `java -version`도 각각 따라 바뀌고, 유효하지 않은 값이면 실패합니다.
즉 **`JAVA_HOME`이 유일한 제어점이며, Metals도 이 값을 따릅니다.**

`sbt`, `scala`, `gradle`, `mvn`은 PATH상 SDKMAN 후보가 첫 번째입니다.
Coursier로도 `sbt`/`scala`를 설치했다면 SDKMAN 쪽이 이깁니다(`whence -a sbt`로 확인 가능).

#### Scala 개발 도구

Scala 린트는 `scalafix`로 실행합니다. Neovim 설정은 `scalafix`를 먼저 찾고, 없으면 `coursier launch scalafix`로 대신 실행합니다(`nvim/lua/config/nvim-lint.lua`).
**둘 다 없으면 Scala 린터 목록이 빈 테이블이 되어 아무 알림 없이 비활성화**되므로, Scala를 다룬다면 위 도구 설치 단계의 `coursier` / `scalafix` 두 명령을 반드시 실행하세요.
Scala/sbt 포매팅은 conform이 아니라 nvim-metals의 저장 시 포맷이 담당합니다(이중 포맷 방지).

```bash
# Metals (Scala 언어 서버) 설정
# 자세한 정보: https://scalameta.org/metals/
# Neovim 설정: https://scalameta.org/metals/docs/editors/vim.html
```

## 설치 방법

모든 설정을 한 번에 적용하려면 다음 명령어를 실행하세요:

```bash
./install
```

이 스크립트는 다음 작업을 수행합니다:

- 스크립트를 ~/bin에 설치
- 설정 파일을 홈 디렉토리에 설치
- zsh 설정(prezto runcoms)을 홈 디렉토리에 설치
- Neovim 설정을 ~/.config/nvim에 설치
- herdr 설정(`config.toml`)을 ~/.config/herdr에 설치
- Ghostty 설정(`config.ghostty`)을 ~/.config/ghostty에 설치
- SBT 설정을 ~/.sbt/1.0에 설치
- fasd 히스토리를 zoxide로 이관 (한 번만)
- Git 글로벌 설정 적용
- Neovim 플러그인 설치

설정을 갱신할 때도 같은 명령을 다시 실행하면 됩니다.

> **덮어쓰기 범위에 주의하세요.** `install`은 대상 파일을 **지운 뒤** 다시 링크합니다.
> 백업(`~/.config/backup_<타임스탬프>/`)에 담기는 것은 Neovim 설정, herdr `config.toml`,
> Ghostty `config.ghostty`, zsh runcom 6개뿐입니다. `settings/`가 홈에 놓는 파일, `~/bin`의 동명 스크립트,
> `~/.sbt/1.0`의 동명 항목은 **백업 없이** 교체됩니다.
> 이 저장소가 관리하지 않는 동명 파일이 홈에 있다면 먼저 옮겨두세요.

## zsh 설정

[prezto](https://github.com/sorin-ionescu/prezto)를 쓰며, **runcoms 원본을 이 저장소가 보유**하고 `./install`이 홈으로 심링크합니다.

```
zsh/.zshenv  → ~/.zshenv  →  이하 동일하게 .zprofile .zshrc .zpreztorc .zlogin .zlogout
```

### 왜 저장소가 갖고 있나

이전에는 `~/.zprezto/runcoms/`를 직접 고치고 `~/.zshrc`가 그 안을 가리켰습니다. 문제는 `~/.zprezto`가 **upstream prezto의 클론**이라는 점입니다.

- 설정 전체가 서드파티 저장소 안의 uncommitted 수정으로만 존재 → `git pull`이나 `git checkout .` 한 번에 사라짐
- 백업은 `zprezto.patch` 하나뿐이었는데, 이 패치는 실제 설정과 어긋나 있었음 (`runcoms/zshenv`가 통째로 빠져 있었고 내용도 달랐음)

지금은 저장소가 원본을 갖고 새 runcom이 **더 이상 `~/.zprezto`를 수정하지 않습니다.**

다만 `./install`이 기존 `~/.zprezto`를 정리해주지는 않습니다. 예전 방식으로 쓰던 장비에서는
홈의 심링크만 바뀌고 클론 안의 로컬 수정은 그대로 남아 pull 때 계속 충돌합니다.
장비마다 한 번씩 직접 확인하세요.

```bash
git -C ~/.zprezto status --short   # 수정이 남아 있으면 아래로 정리
git -C ~/.zprezto diff > ~/zprezto-local.patch   # 필요하면 먼저 보관
git -C ~/.zprezto checkout -- runcoms/
git -C ~/.zprezto pull
```

### 비밀정보는 저장소에 넣지 않습니다

**이 저장소는 GitHub 공개 저장소입니다.** API 키·토큰은 추적하지 않는 `~/.zshenv.local`에 두고, `zsh/.zshenv`가 있을 때만 읽습니다.

```bash
# ~/.zshenv.local  (권한 600, git 추적 대상 아님)
export SOME_API_KEY=...
```

```zsh
# zsh/.zshenv 끝부분
if [[ -f "$HOME/.zshenv.local" ]]; then
  source "$HOME/.zshenv.local"
fi
```

**사내 전용 설정도 마찬가지입니다.** 사내 호스트명·URL·프로파일은 토큰이 아니어도 조직 내부
구조를 드러내므로 추적하지 않습니다. 세 곳으로 나눠 둡니다.

| 파일 | 용도 | 읽는 곳 |
| --- | --- | --- |
| `~/.zshenv.local` | API 키 등 비밀정보 | `zsh/.zshenv` |
| `~/.zprofile.local` | 사내 URL·AWS 프로파일 | `zsh/.zprofile` |
| `~/.zshrc.local` | 사내 SSH 별칭 등 | `zsh/.zshrc` |

새 장비에서는 이 세 파일을 직접 만들어야 합니다. 커밋 전에는 반드시 확인하세요.

```bash
grep -rniE "(export|typeset)[[:space:]]+[A-Za-z_]*(TOKEN|SECRET|API_?KEY|PASSWORD|CREDENTIAL)" zsh/
# 사내 호스트명·URL도 함께 본다 (토큰만 찾으면 놓친다)
grep -rniE "kakaocorp|kakao\.com|daum|9rum|agit|StrictHostKeyChecking|/Users/[a-z]+" zsh/
```

### Node 버전 — 터미널과 스크립트가 다릅니다 (의도된 것)

`nvm`은 `.zshrc`에서 설정되고 `.zshrc`는 **인터랙티브 셸에서만** 읽힙니다. 그래서 Node 제공자가 갈립니다.

| 실행 형태 | Node |
| --- | --- |
| 터미널 (`zsh -l -i`) | nvm의 기본 버전 (`~/.nvm/alias/default`) |
| 스크립트 (`zsh -c`, `zsh -l -c`) | Homebrew node |

nvm이 원래 인터랙티브 전용으로 설계된 결과이며, **이 저장소는 이 비대칭을 그대로 유지합니다.**
통일하려면 PATH 주입을 `zsh/.zshenv`로 올려야 하는데(모든 스크립트 실행에 영향) 그렇게 하지 않았습니다.

빌드 스크립트나 CI에서 특정 Node 버전이 필요하면 그 안에서 명시적으로 지정하세요.
터미널에서 보이는 버전을 전제하면 안 됩니다.

```bash
node -v                 # 터미널: nvm 기본 버전
zsh -c 'node -v'        # 스크립트: Homebrew node
```

### nvm이 조용히 깨질 수 있는 지점

`nvm.sh`는 `EXTENDED_GLOB` 아래에서 `${NVM_ALIAS_LINE%%#*}`가 `bad pattern: #*`로 실패합니다.
prezto completion 모듈이 이 옵션을 켜므로(`~/.zprezto/modules/completion/init.zsh:38`)
아무 대책 없이 `nvm.sh`를 source하면 **`~/.nvm/alias/default`가 무시되고 조용히 system node로 떨어집니다.**
오류도 표시되지 않습니다.

`zsh/.zshrc`가 로드 시점과 이후 모든 `nvm` 호출에서 이 옵션을 끕니다. 증상이 의심되면:

```bash
nvm current          # system 이면 default가 적용되지 않은 것
nvm_alias default    # bad pattern: #* 이 나오면 EXTENDED_GLOB 문제
```

### 줄 편집 키 (vi 키맵)

커맨드라인은 vi 키맵입니다(`.zpreztorc`의 `key-bindings 'vi'`). 터미널이 emacs 키맵을
전제로 보내는 시퀀스를 삽입·명령 모드 양쪽에서 받도록 `.zshrc`가 바인딩합니다.

| 키 | 터미널이 보내는 것 | 동작 |
| --- | --- | --- |
| `Alt+←` / `Alt+→` | `^[b` / `^[f` | 이전 / 다음 단어로 이동 |
| `Cmd+←` / `Cmd+→` | `^A` / `^E` | 줄 처음 / 줄 끝으로 이동 |

`Cmd+←`/`Cmd+→`는 Herdr 앱에서만 이 시퀀스로 옵니다. Ghostty에서는 탭 이동에 묶어
두었습니다(`ghostty/config.ghostty`).

### 디렉토리 점프와 검색

| 키/명령 | 동작 |
| --- | --- |
| `z <검색어>` | 방문 빈도·최근성 기준으로 바로 이동 (zoxide) |
| `zi <검색어>` / `j` | fzf로 후보를 골라 이동 |
| `^R` | 히스토리 퍼지 검색 (fzf) |
| `^T` | 파일 선택 후 커맨드라인에 삽입 |
| `alt+c` | 하위 디렉토리 선택 후 cd |
| `Up` / `Down` | 입력한 접두어로 히스토리 검색 (prezto) |
| `^F` / `^E` | 인라인 추천 한 단어 / 줄 끝까지 수락 |

이전에는 prezto의 fasd 모듈을 썼고 대화형 점프 `j` 하나만 등록되어 있었습니다.
습관을 유지하려고 `j`를 zoxide의 `zi`에 붙였습니다.

**fasd 히스토리 이관은 `./install`이 자동으로 합니다.** 직접 돌릴 수도 있습니다.

```bash
./script/zoxide-import-fasd.sh --dry-run   # 어느 DB를 읽을지 확인
./script/zoxide-import-fasd.sh             # 이관 (마커로 한 번만)
```

> `zoxide import fasd`를 직접 쓰지 마세요. **두 도구의 기본 DB 경로가 다릅니다.**
> fasd는 `$XDG_CACHE_HOME/fasd` 또는 `~/.cache/fasd`를 쓰는데 zoxide의 임포터는
> `~/.fasd`를 읽습니다. 인자 없이 실행하면 활성 DB가 아니라 오래된 잔재를 가져옵니다.
> 실제로 그렇게 해서 8개월 묵은 DB(유효 디렉토리 61개)만 넘어간 적이 있고,
> 활성 DB로 다시 하니 156개였습니다. 스크립트가 이 순서를 대신 처리합니다.
>
> `--merge`는 기존 점수에 더하는 방식이라 반복 실행하면 점수가 부풀려집니다.
> 스크립트가 마커 파일(`~/.cache/zsh/.fasd-imported-to-zoxide`)로 한 번만 돌게 막습니다.

### 알아두어야 할 정책 결정

**`EDITOR`/`VISUAL`을 무조건 덮어씁니다.** prezto 기본값은 `[[ -z "$EDITOR" ]]` 가드를
두지만 이 저장소는 쓰지 않습니다. 외부에서 `EDITOR=vim`을 설정해도 로그인 셸에서
`nvim`으로 바뀝니다. herdr 서버 프로세스에 이전 값이 굳어 있으면 가드가 있는 한
서버를 재시작할 때까지 새 값이 반영되지 않기 때문입니다.
세션 단위로 다른 에디터가 필요하면 명령에 직접 붙이세요: `EDITOR=vim git commit`

**히스토리를 모든 패인이 공유합니다.** prezto history 모듈이 `SHARE_HISTORY`를 켜므로
(`~/.zprezto/modules/history/init.zsh`) 패인 A에서 친 명령이 패인 B의 `Up`·인라인 추천·
`^R` 검색에 즉시 나타납니다. herdr로 에이전트를 여러 패인에서 돌리면 서로 무관한 명령이
섞이고, 실수로 재실행할 여지가 생깁니다.

민감한 값을 명령줄에 직접 쓰면 `~/.zsh_history`(권한 600)에 남아 모든 패인의 추천과
검색에 노출됩니다. 앞에 **공백 한 칸**을 두면 `HIST_IGNORE_SPACE`로 기록되지 않습니다.

패인별로 독립시키려면 prezto 로드 **뒤에** 끕니다. prezto history 모듈은
`setopt SHARE_HISTORY`를 하드코딩하므로(`~/.zprezto/modules/history/init.zsh:15`)
zstyle로는 끌 수 없습니다.

```zsh
# zsh/.zshrc — prezto source 뒤 아무 곳
unsetopt share_history
```

종료 시 병합은 유지됩니다(`APPEND_HISTORY` ON, `INC_APPEND_HISTORY` off — 실측 확인).

**`zsh -i -c`에서 stderr에 경고 두 줄이 나옵니다.**
`(eval):1: can't change option: zle` — fzf의 두 스크립트가 옵션을 저장·복구할 때
ZLE이 활성화되지 않은 셸에서 `zle` 옵션을 건드리려 해서 생깁니다.
실제 터미널 세션과 비인터랙티브 셸에는 영향이 없고, `zle` 옵션이 두 경우 모두 ON이라
가드로 구분할 수 없습니다. 자동화에서 `zsh -i -c`를 쓸 때 stderr를 걸러야 합니다.

### 설정 변경

심링크이므로 어느 쪽을 고쳐도 같은 파일입니다.

```bash
$EDITOR zsh/.zshrc
exec zsh -l        # 새 셸로 확인
git diff zsh/
```

시작 시간이 신경 쓰이면 `zprof`로 봅니다. **`total` 열이 아니라 `self` 열을 보세요** —
`total`은 자식 함수 시간을 포함하므로 부모(`pmodload` 등)와 자식을 함께 더하면 중복 계상됩니다.

```bash
zsh -dfic 'zmodload zsh/zprof; source ~/.zshrc; zprof' | head -12
```

`zsh -dfic`로 시작 파일을 건너뛰고 명시적으로 source해야 합니다. 그러지 않으면 prezto가
두 번 로드되어 수치가 부풀려집니다.

## Neovim 설정 (0.13 기반)

### 플러그인 구성

주석은 내장 `gc`와 `gcc`, 스니펫 전개는 `vim.snippet`을 사용합니다. 자동완성 메뉴는 blink.cmp가 담당합니다.

| 용도 | 플러그인 | 설정 기준 |
| --- | --- | --- |
| 설치와 로드 | lazy.nvim | 명령, 키 입력, 파일 형식에 맞춰 로드하고 버전은 머신별로 관리합니다. |
| 코드 편집 | nvim-autopairs, mini.surround, multicursor.nvim, vim-illuminate | 입력 중 괄호 닫기, 기존 코드 감싸기, 여러 위치 편집, 같은 단어 강조와 이동을 담당합니다. |
| 자동완성 | blink.cmp, friendly-snippets, lazydev.nvim | Lua에서만 lazydev를 추가하고 Git 커밋 메시지에서는 버퍼 단어만 제안합니다. |
| 언어 서버 | nvim-lspconfig, nvim-metals, fidget.nvim | 일반 서버는 `vim.lsp.enable()`로 한 번에 켭니다. Scala, sbt, Java에는 Metals를 붙이고 작업 진행 상황을 표시합니다. |
| 개발 도구 설치 | mason.nvim, mason-lspconfig.nvim, mason-tool-installer.nvim | 지정한 언어 서버는 자동 설치하고 린터와 포매터는 수동 설치합니다. |
| 구문 분석과 선택 | nvim-treesitter, nvim-treesitter-textobjects | 구문 강조와 함수, 클래스 등 코드 단위 선택에 사용합니다. |
| 포맷과 진단 | conform.nvim, nvim-lint, trouble.nvim | 포맷과 린트를 분리하고 진단과 참조 결과는 목록으로 봅니다. |
| 파일과 검색 | nvim-tree.lua, fff, fzf-lua | 디렉터리는 트리로 열고 파일과 본문은 FFF로, 키맵과 Git 이력은 fzf-lua로 검색합니다. |
| Git | gitsigns.nvim, diffbandit.nvim, vim-fugitive | 변경 단위 편집은 Gitsigns, 나란히 비교하기는 DiffBandit, 저장소 명령은 `:Git`을 사용합니다. |
| 버퍼와 상태 표시 | bento.nvim, mini.bufremove, lualine.nvim | 창 배치를 유지하며 버퍼를 닫고 파일과 진단 상태를 표시합니다. |
| 화면과 키 안내 | catppuccin, nvim-web-devicons, indent-blankline.nvim, which-key.nvim | 테마, 아이콘, 들여쓰기 표시, 단축키 안내를 담당합니다. |

### 핵심 기능 활용

#### 진단 개선 (중앙화된 설정)
- **중앙화된 진단 설정**: `config/diagnostics.lua`에서 모든 진단 관련 설정을 통합 관리
- **3가지 진단 모드**: 
  - `default`: Signs + lualine (중복 방지, 깔끔한 표시)
  - `performance`: ERROR만 표시 (최소한의 정보)
  - `development`: 모든 표시 방식 활성화 (상세한 정보)
- **구분되는 진단 아이콘**: ✘ (오류), ▲ (경고), ● (정보), ◆ (힌트)
- **중복 방지**: lualine과 virtual text/lines 간 중복 표시 제거
- 개선된 진단 정렬 및 필터링
- 대용량 파일 자동 감지 및 진단 최적화
- 통합된 키맵: `<leader>dt` (virtual text 토글), `<leader>dm` (모드 전환)

### 설정 구조

```
nvim/
├── init.lua                # 메인 설정
├── .luarc.json             # lua_ls 설정 (에디터와 script/nvim-luals-check.sh가 공유)
├── stylua.toml             # Lua 포매터 설정
└── lua/
    ├── init.lua            # 핵심 설정 (옵션, autocmd)
    ├── keys.lua            # 키매핑 (기본 매핑과 충돌하지 않게 구성)
    ├── plugin.lua          # lazy.nvim 플러그인 관리자
    ├── utils.lua           # 유틸리티 함수
    ├── cache_manager.lua   # 대용량 파일/버퍼 캐시 관리
    ├── config/             # 플러그인별 설정 (diagnostics.lua = 중앙화된 진단 설정,
    │                       #  herdr.lua = Herdr 터미널 안에서 pane 모양 맞춤)
    └── plugins/            # 플러그인 정의
```

### 설치 및 사용

1. **Neovim 0.13 이상 설치 확인**
   ```bash
   nvim --version  # v0.13.0 이상이어야 함
   ```

2. **설정 설치**
   ```bash
   ./install
   ```
   `./install`이 기존 설정을 `~/.config/backup_<타임스탬프>/`로 백업한 뒤
   `nvim/` 안의 항목을 `~/.config/nvim`으로 **심링크**합니다.

   > `cp -r nvim ~/.config/`로 복사하지 마세요. 복사하면 저장소와 연결이 끊겨
   > 이후 `git pull`이 반영되지 않고, 편집한 내용도 저장소에 남지 않습니다.

3. **Neovim 실행 및 플러그인 설치**
   ```bash
   nvim
   # lazy.nvim이 자동으로 플러그인을 설치합니다
   ```

4. **린터·포매터 설치 (수동, 필수)**
   ```vim
   :MasonToolsInstall
   ```
   LSP 서버(`lua_ls`, `ts_ls`, `eslint`, `oxlint`, `marksman`)는 mason-lspconfig가
   파일을 열 때 자동으로 설치합니다. 반면 린터·포매터(`selene`, `stylua`, `prettier`)는
   **이 명령을 직접 실행해야 설치됩니다.** mason-tool-installer를 의도적으로 수동 전용으로
   두었기 때문입니다(`nvim/lua/config/mason-tool-installer.lua` 주석 참고).
   실행하지 않으면 포맷과 린트가 아무 오류 없이 조용히 동작하지 않습니다.

   진행 상황은 `:Mason`으로 확인합니다. 설치가 끝날 때까지 기다려야 하는 스크립트에서는 `:MasonToolsInstallSync`를 사용합니다.

   Python 도구(`ruff`, `pyright`)는 mason이 아니라 Homebrew로 설치합니다.
   ```bash
   brew install ruff pyright
   ```
   `lua/init.lua`에서 Mason의 bin을 `PATH` 앞에 추가하므로, 예전에 mason으로 설치한 적이 있다면
   `:MasonUninstall ruff pyright`로 지워야 Homebrew 설치본이 쓰입니다.

### 환경 변수 옵션

성능 최적화 및 디버깅을 위한 환경 변수:

```bash
# 성능 모니터링 활성화
export NVIM_PERF_MONITOR=1

# 캐시 디버그 정보 표시 (cache_manager.lua)
export NVIM_CACHE_DEBUG=1

# 프로파일링 활성화 (plugin.lua — /tmp/nvim-profile.log)
export NVIM_PROFILE=1
```

이 세 개가 설정이 실제로 읽는 전부입니다.
(예전 문서에 있던 `NVIM_TS_DEBUG`는 참조하는 코드가 없어 아무 효과가 없었으므로 지웠습니다.)

### 주요 키매핑

#### Neovim 기본 매핑 (0.11+에서 자동 제공)
- `grn`: LSP 이름 변경
- `grr`: LSP 참조 찾기
- `gri`: LSP 구현 찾기
- `gO`: 문서 심볼
- `gra`: 코드 액션
- `<C-S>` (삽입 모드): 시그니처 도움말

#### 추가 최적화 매핑
- `<leader>e`: 진단 플로팅 창 표시 (`config/diagnostics.lua`)
- `<leader>dt`: 진단 virtual text 토글
- `<leader>dm`: 진단 모드 전환 (default / performance / development)
- `<Leader>Lt`: 현재 버퍼의 자동완성(blink.cmp) 켜기/끄기
- `jj`: 삽입 모드 빠져나오기
- `:q` / `:wq` / `:x` (`<Leader>Q`, `<Leader>X`): 파일 창이 하나뿐이고 다른 버퍼가 남아 있으면
  창이 아니라 **현재 버퍼만** 닫고 다른 파일 버퍼를 보여 줌 (옆에 트리·help·quickfix 창이
  있어도 같음). 마지막 버퍼라 닫으면 트리만 남을 때는 nvim을 종료하되, 다른 버퍼에 저장 안 된
  변경이 있으면 `:q!`여도 거부. 파일 분할이 또 있을 때, diff 중일 때, 트리·help·quickfix 창
  안에서는 내장 동작 그대로. 명령줄이 정확히 `q`/`wq`/`x`(+`!`)일 때만 적용되고
  `:q | …`, `:wq 파일`, `:2q` 등은 내장 명령이 받음 (`config/bufdelete.lua`의 `smart_quit`)

> Virtual lines 토글(`<leader>dl`)은 표시 중복 때문에 **비활성 상태**입니다.
> `config/diagnostics.lua`에 주석으로 남아 있으니 필요하면 풀어서 쓰면 됩니다.

## 주요 플러그인 사용법

### mini.surround로 기존 텍스트 감싸기

`<leader>`는 스페이스입니다. 일반 모드의 `s`와 `S`는 내장 동작을 유지합니다.

| 입력 | 결과 |
| --- | --- |
| `<Space>saiw)` | 커서가 놓인 단어 `hello`를 `(hello)`로 감쌉니다. |
| `<Space>sr)]` | `(hello)`를 `[hello]`로 바꿉니다. |
| `<Space>sd]` | `[hello]`에서 대괄호를 지웁니다. |
| 영역 선택 후 `<Space>sa"` | 선택한 텍스트에 큰따옴표를 씌웁니다. |

### Bento 버퍼 전환

상단 탭 바에서 파일 이름 옆에 붙은 글자가 선택 키입니다(버퍼가 아주 많으면 두 글자). 파일 편집 창에서 `<Space>bb`를 누른 뒤 해당 글자를 입력하면 이동합니다.
창이나 버퍼를 옮기면 선택 모드가 해제됩니다. nvim-tree에서는 `D`가 파일을 휴지통으로 보내는 키이므로 버퍼 선택은 편집 창에서 시작하세요.
선택 모드에서는 `←`와 `→`로 페이지를 바꾸고 `Esc`로 나갑니다. `D` 다음에 글자를 입력하면 기존 `:Bdelete`로 닫습니다.
`L` 다음에 글자를 입력하면 잠금을 전환하고, `Esc`로 나가거나 `Enter`로 열기 모드로 돌아갈 때까지 잠금 모드에 머뭅니다.
Bento의 자동 삭제를 꺼 두어서 잠금은 표시만 바꾸며 `D`로 닫는 것도 막지 않습니다.
`D`·`L`·`K`는 라벨로 쓰지 않습니다(`K`는 LSP hover).

탭 바는 최근 접근순이며 `<Space>bn`과 `<Space>bp`는 Neovim의 버퍼 번호 순서를 따릅니다.
수정한 파일은 색으로 구분하고 진단 수는 하단 lualine에서 봅니다. 탭 바는 마우스로 누를 수 없습니다.

### 검색과 Git 변경 검토

- `Ctrl-P` 또는 `<Space>ff`로 FFF 파일 검색을 열고 `<Space>fg`로 본문을 검색합니다. 본문 검색에서 `Shift-Tab`으로 일반 문자열, 정규식, 퍼지 검색을 전환합니다.
- `<Space>fT`로 마지막 FFF 검색을 다시 엽니다. `Ctrl-J/K`로 결과를 이동하고 `Ctrl-Q`로 quickfix에 보냅니다.
- fzf-lua는 `<Space>fF`로 파일을, `<Space>fG` 또는 `,ag`로 본문을 검색합니다. `<Space>fr`로 재개하고 `Ctrl-T`로 Trouble에 보냅니다.
- FFF는 설치 시 rustup의 stable 툴체인으로 빌드합니다. 문제가 있으면 `:FFFHealth`로 확인하고 `:Lazy build fff`로 다시 빌드합니다.
- `<Space>gd`는 전체 변경, `<Space>gf`는 현재 파일 변경, `<Space>gs`는 스테이징한 변경을 DiffBandit에서 비교합니다. `q`로 닫습니다.
- `<Space>fk`로 키맵을 찾고 `<Space>fj`로 이전 점프 위치를 찾습니다.
- `<Space>fc`로 현재 파일의 커밋 이력을 보고 `<Space>fs`로 변경된 파일을 찾습니다.
- `[c`와 `]c`로 변경 사이를 이동합니다. `<Space>td`는 현재 변경을 본문에서, `<Space>hp`는 팝업에서 보여줍니다.
- `<Space>hs`는 커서 아래 변경을 스테이징합니다. 해당 위치에 미스테이징 변경이 없으면 스테이징을 해제합니다. 마지막 스테이징을 취소하던 `<Space>hu` 매핑은 제거했습니다.

### multicursor.nvim (멀티 커서 편집)

[multicursor.nvim](https://github.com/jake-stewart/multicursor.nvim) 플러그인을 사용하면 여러 위치에서 동시에 텍스트를 편집할 수 있습니다.
(이전에는 vim-visual-multi를 썼으나 upstream이 2024-09에 멈춰 이전했습니다.)

주요 키 매핑:

- `<C-n>`: 커서 아래 단어의 다음 일치에 커서 추가 (단어 경계 기준)
- `<C-Down>`/`<C-Up>`: 아래/위 줄에 커서 추가
- `<C-a>` (visual): 선택 영역의 모든 일치에 커서 추가
- `<C-q>`: 커서 일시 비활성/재활성
- `<C-LeftMouse>`: 클릭 위치에 커서 추가
- `<leader>ma`: 모든 일치에 커서 추가 (normal)
- `<leader>mp`: 현재 위치에 커서 추가
- `<leader>mn`/`<leader>mN`: 다음 일치 건너뛰기 / 이전 일치에 커서 추가
- `<leader>m/`: 검색 결과 전체에 커서 (`smartcase` 반영)

커서가 여러 개일 때만 동작하는 키:

- `<leader>m[`/`<leader>m]`: 이전/다음 커서로 전환
- `<leader>mx`: 주 커서 삭제
- `<Esc>`: 커서 정리 (비활성 상태면 재활성)

일반 모션(`h`/`l`/`w` 등)과 `u`/`<C-r>`는 모든 커서에 그대로 적용되므로 별도 키가 없습니다.

vim-visual-multi와 달리 `<C-n>`은 단어를 시각적으로 선택하지 않고 커서만 놓습니다.
단어를 바꾸려면 `ciw`를 쓰거나, 커서를 다 모은 뒤 `viw`를 한 번 눌러(모든 커서에 적용됩니다)
선택한 다음 `c`를 누르세요.

주의: `<C-n>` 계열은 항상 대소문자를 구분합니다(플러그인이 검색식에 `\C`를 강제).
대소문자를 무시하려면 `/패턴`으로 검색한 뒤 `<leader>m/`를 쓰세요.

Neovim 0.13부터 `Q`는 매크로 반복이 아니라 내장 멀티커서를 놓습니다. 이 플러그인과는 따로 동작하며,
내장 해제 키 `<C-l>`은 창 이동이라 `<Esc>`가 대신 내장 커서를 지웁니다(`gQ`로 복원).

자세한 설정은 `nvim/lua/config/multicursor.lua` 파일을 참조하세요.

### trouble.nvim (진단 및 참조 뷰어)

[trouble.nvim](https://github.com/folke/trouble.nvim) 플러그인은 코드의 진단, 참조, 정의, 심볼 등을 보기 쉽게 표시해주는 도구입니다.

주요 키 매핑:

- `<leader>xx`: 진단 목록 표시
- `<leader>xX`: 현재 버퍼의 진단 목록 표시
- `<leader>xL`: 로케이션 리스트 표시
- `<leader>xQ`: 퀵픽스 리스트 표시
- `<leader>xl`: LSP 참조/정의/구현 결과 표시
- `<leader>xs`: 문서 심볼 표시

fzf-lua와의 연동:

- fzf-lua로 검색 후 `<C-t>` 키를 누르면 결과가 Trouble 뷰에 표시됩니다.

Trouble 뷰 내부 키 바인딩:

- `o` 또는 `<CR>`: 항목 열기
- `<C-x>`: 가로 분할로 항목 열기
- `<C-v>`: 세로 분할로 항목 열기
- `<tab>/<S-tab>`: 다음/이전 항목으로 이동
- `q`: Trouble 뷰 닫기
- `r`: 목록 새로고침
- `p`: 미리보기 토글
- `m`: 필터/검색 토글

명령어 예제:

- `:Trouble diagnostics`: 모든 파일의 진단 목록 표시
- `:Trouble lsp_references`: 현재 심볼의 참조 표시
- `:Trouble symbols`: 문서 심볼 목록 표시

자세한 설정은 `nvim/lua/config/trouble.lua` 파일을 참조하세요.

## 설정 커스터마이징

### Neovim 설정 수정

Neovim 설정은 다음 파일들에서 관리됩니다:

- `nvim/init.lua`: 메인 설정 파일
- `nvim/lua/init.lua`: 기본 설정
- `nvim/lua/keys.lua`: 키 매핑
- `nvim/lua/config/`: 각 플러그인 설정
- `nvim/lua/plugins/`: 플러그인 정의

## iTerm2 설정

### vim 스타일 복사 모드 활성화

iTerm2에서는 키보드만으로 텍스트를 선택하고 복사할 수 있는 vim 스타일의 복사 모드를 제공합니다.

#### 설정 방법

1. 다음 명령어를 실행하여 vim 스타일 복사 모드를 활성화합니다:
   ```bash
   defaults write com.googlecode.iterm2 DeprecatedCopyMode -bool true
   ```

2. iTerm2를 완전히 종료하고 다시 실행합니다 (Command+Q로 종료 후 재실행).

#### 사용 방법

1. 복사 모드 진입:
   - `Cmd+Shift+C` 단축키 사용
   - 또는 메뉴에서 Edit > Copy Mode 선택

2. vim 스타일 키 바인딩:
   - 기본 이동: `h`, `j`, `k`, `l`
   - 선택 모드: `v`(문자 단위), `V`(라인 단위), `Ctrl+v`(사각형 선택)
   - 이동 명령어: `w`, `b`, `0`, `$`, `G` 등
   - 복사: `y` 또는 `Ctrl+k`
   - 종료: `Esc`, `q`, `Ctrl+c`, `Ctrl+g`

3. 추가 명령어:
   - `Ctrl+space`: 선택 중지
   - `o`: 커서와 선택 끝점 위치 교환
   - 단어 이동: `w`(다음 단어), `b`(이전 단어)
   - 화면 이동: `H`(화면 상단), `M`(화면 중앙), `L`(화면 하단)
   - 페이지 이동: `Ctrl+f`(페이지 다운), `Ctrl+b`(페이지 업)

복사 모드 중에는 터미널 내용이 업데이트되지 않으며, 키보드만으로 효율적으로 텍스트를 선택하고 복사할 수 있습니다.

## Ghostty 설정

[Ghostty](https://ghostty.org)는 GPU 렌더링 터미널 에뮬레이터입니다.
이 저장소는 `ghostty/config.ghostty` 하나만 관리하며, `./install`이 이를 `~/.config/ghostty/config.ghostty`로 심링크합니다.

```bash
brew install --cask ghostty
```

설정 내용은 iTerm2 기본 프로파일(`No Tmux`)에서 이식했습니다. 폰트는 [필수 폰트 설치](#필수-폰트-설치)의 Meslo LG Nerd Font를 그대로 쓰고, 한글은 D2Coding으로 폴백합니다.

### 파일 이름이 `config`가 아닌 이유

Ghostty는 `~/.config/ghostty/config`와 `~/.config/ghostty/config.ghostty`를 **둘 다** 읽습니다(1.3.1 실측: 확장자 없는 `config`만 두고 `window-width`를 바꿔도 적용됩니다).
확장자가 있는 쪽은 편집기가 문법 강조를 걸어 주므로 이쪽을 씁니다. 두 파일을 함께 두면 양쪽이 모두 로드되고(`config` → `config.ghostty` 순서라 겹치는 항목은 뒤쪽이 이김) 저장소가 설정하지 않는 항목이 조용히 남으므로 하나만 둘 것 — `./install`이 `config`가 있으면 경고합니다.

macOS에는 `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`라는 경로가 하나 더 있고 이쪽도 로드됩니다(Ghostty가 빈 파일로 만들어 둡니다).
저장소는 XDG 경로만 관리하므로, 이 파일에 내용을 넣으면 저장소 설정과 함께 로드됩니다. 비어 있는지 확인하세요.

### 디렉토리 전체가 아니라 파일 하나만 링크하는 이유

Ghostty 자체는 `~/.config/ghostty`에 아무것도 쓰지 않지만, 코딩 에이전트를 이 디렉토리에서 실행하면 `.claude` 같은 상태 디렉토리가 생깁니다.
`install.sh`의 디렉토리 순회를 쓰면 저장소 쪽 `ghostty/`에 같은 이름이 생기는 순간 홈의 그 디렉토리를 `rm -rf`하고 링크로 덮어씁니다(`isIgnored`는 `.omo`/`.sisyphus`만 걸러 `.claude`는 통과).
herdr과 같은 이유로 대상을 `config.ghostty` 하나로 고정합니다.

### iTerm2 → Ghostty 이식 내역

| iTerm2 설정 | Ghostty |
| --- | --- |
| Normal Font = `MesloLGMNFM-Regular 14` | `font-family = MesloLGM Nerd Font Mono`, `font-size = 15` (일부러 키움, 아래 참고) |
| ASCII/Non-ASCII Ligatures 끔 | `font-feature = -calt` / `-liga` / `-dlig` |
| Use Bright Bold | `bold-color = bright` |
| Solarized Dark 색상 22개 | `theme = Solarized Osaka Night` (내장 테마, 일부러 다른 팔레트 — 아래 참고) |
| Box 커서, Blinking Cursor 끔 | `cursor-style = block`, `cursor-style-blink = false` |
| Columns 80 × Rows 25 | `window-width = 80`, `window-height = 25` |
| Transparency 0, Blur 끔 | `background-opacity = 1`, `background-blur = false` |
| Dim inactive split panes (0.049) | `unfocused-split-opacity = 0.95` |
| Custom Directory = No | `working-directory = home` |
| Option Key Sends = Esc+ (좌/우) | `macos-option-as-alt = true` |
| 소리·시각 벨 + 알림 | `bell-features = system,attention,title,border` |
| AllowClipboardAccess (프로그램의 클립보드 **쓰기** 허용) | Ghostty 기본값 `clipboard-write = allow`가 이미 같은 권한이라 **설정 없음** |

`cursor-style` / `background-opacity` / `background-blur`는 1.3.1 기본값과 같은 값이지만, 이식 대조표로 쓰라고 파일에 남겨 두었습니다(동작 변화는 없음).

기본값과 달라서 **직접 채워 넣은** 항목 두 개:

- **한글 폰트**: Meslo에는 한글 글리프가 없어 폴백이 일어나는데, Ghostty의 자동 폴백은 `PCMyungjo`(명조체)를 고릅니다. `font-family = D2Coding`과 `font-family = Apple SD Gothic Neo`를 순서대로 명시했습니다(`font-family`를 여러 번 쓰면 뒤쪽이 폴백). 두 벌인 이유는 [바로 아래](#한글-폰트를-두-벌-지정하는-이유).
- **탭 이동**: Ghostty 기본 탭 이동은 `cmd+shift+[`/`]`와 `ctrl+tab`뿐이라 `keybind = cmd+arrow_left=previous_tab` / `cmd+arrow_right=next_tab`을 추가했습니다. **`cmd+방향키`는 비어 있던 자리가 아닙니다** — Ghostty 기본값은 `super+arrow_left=text:\x01`(Ctrl-A, 줄 처음) / `super+arrow_right=text:\x05`(Ctrl-E, 줄 끝)이고, 이 두 줄이 그것을 덮습니다. 줄 이동이 더 필요하면 주석 처리하세요.

iTerm2와 **일부러 다르게** 둔 항목 네 개:

- **`theme = Solarized Osaka Night`** — 이름과 달리 Solarized가 아니라 Tokyo Night 팔레트입니다(배경 `#1a1b26`, 전경 `#c0caf5`). iTerm2 프로파일 색을 그대로 옮긴 테마는 `iTerm2 Solarized Dark`이고, 그쪽은 팔레트 8(bright black)만 다릅니다 — iTerm2가 배경과 같은 `#002b36`으로 둬서 bold/bright 검정 글자가 보이지 않던 것을 `#335e69`로 바꾼 것. 이식 그대로 쓰려면 그 줄로 되돌리면 됩니다.
- **`font-size = 16`** (iTerm2는 14)
- **`confirm-close-surface = true`** (iTerm2는 Prompt Before Closing / PromptOnQuit 둘 다 끔) — herdr 서버가 터미널의 자식 프로세스라(`Ghostty → login → zsh → herdr → herdr server`) `false`면 `cmd+w`/`cmd+q` 한 번에 안에서 돌던 에이전트가 확인 없이 전부 죽습니다.
- **`shell-integration-features = ssh-env`** — iTerm2는 `TERM=xterm-256color`를 보냈지만 Ghostty 기본값은 `xterm-ghostty`이고, terminfo가 없는 원격 서버에서는 셸이 깨집니다. `ssh-env`는 ssh 연결에서만 `TERM`을 `xterm-256color`로 되돌립니다. 대안인 `ssh-terminfo`는 접속하는 원격 호스트의 `~/.terminfo`에 Ghostty terminfo를 설치하므로 기본으로 켜지 않았습니다.

옮기지 않은 것:

- **Scrollback 10000줄** — Ghostty의 `scrollback-limit`은 줄이 아니라 바이트(기본 10MB)입니다. 단위가 달라 환산이 불가능하니 "더 넉넉하다"고 단정할 수는 없지만, 한 줄이 평균 1KB를 넘지 않는 일반적인 출력에서는 10,000줄보다 많이 담습니다
- **vim 스타일 복사 모드** — Ghostty 1.3.1에는 copy mode 자체가 없어 `cmd+shift+c`가 동작하지 않습니다. 대안은 [복사 모드 대신 무엇을 쓰나](#복사-모드-대신-무엇을-쓰나) 참고
- **탭 스타일 Minimal** — 가장 가까운 값은 `macos-titlebar-style = tabs`지만 기본 transparent titlebar를 그대로 씁니다(설정 파일에 주석으로 남겨 둠)
- **세 손가락 스와이프 제스처, 마우스 버튼 매핑, Badge/Link 색** — Ghostty에 해당 설정이 없습니다
- **`tmux` / `Default` 프로파일의 Initial Text** — Ghostty에는 프로파일 개념이 없습니다. 필요하면 `ghostty -e "tmux attach -t base"`로 실행하세요
- **`Non Ascii Font = NanumGothic`** — 이 폰트가 설치돼 있지 않고 `Use Non-ASCII Font`도 꺼져 있어 iTerm2에서도 쓰이지 않던 값입니다

### 한글 폰트를 두 벌 지정하는 이유

한글 폴백이 `D2Coding` → `Apple SD Gothic Neo` 두 단계입니다. 한 벌로는 안 됩니다.

**1. D2Coding — 격자에 맞는 폭**

터미널은 한글을 East Asian Wide로 보고 정확히 2셀에 그립니다.
Meslo 기준 2셀은 `2 × 0.6021em = 1.2042em`이고, 그 폭에 글리프가 왜곡 없이 얹히는지는 폰트 자신의 **한글 : 라틴 advance 비율**이 결정합니다.
CoreText로 100pt에서 실측한 값:

| 폰트 | `A` | `한` | 비율 |
| --- | --- | --- | --- |
| D2Coding | 50.00 | 100.00 | **2.00** |
| Apple SD Gothic Neo | 60.50 | 86.50 | 1.43 |

`Apple SD Gothic Neo`는 비등폭 UI 폰트라 한글이 제 라틴 폭의 1.43배뿐입니다.
2셀 격자에 올리려면 40% 가까이 늘려야 하고, 그래서 한글만 영문과 크기·획 굵기가 어긋나 보입니다.
D2Coding은 애초에 2:1로 그려져 있어 균일하게 확대하면 격자에 그대로 떨어집니다. 한자·가나도 D2Coding이 같은 격자로 그립니다.

**2. Apple SD Gothic Neo — 조합형 자모**

D2Coding에는 조합형 자모(U+1100–11FF)가 **없습니다**(실측: 이 영역은 `PCMyungjo`로 떨어집니다).
macOS는 파일명을 NFD(조합형)로 저장하므로, 이 줄을 빼면 `ls`에 찍히는 한글 파일명이 명조체 낱자로 흩어집니다.

```bash
# 완성형 (U+D55C U+AE00) → D2Coding
ghostty +show-face --string="한글"

# 조합형 (U+1112 U+1161 U+11AB …) → Apple SD Gothic Neo
# macOS가 한글 파일명을 저장하는 형태
ghostty +show-face --string="$(python3 -c 'import unicodedata; print(unicodedata.normalize("NFD", "한글"))')"
```

### 복사 모드 대신 무엇을 쓰나

iTerm2에서 `Cmd+Shift+C`로 쓰던 [vim 스타일 복사 모드](#vim-스타일-복사-모드-활성화)는 Ghostty에 없습니다. 위치에 따라 대체재가 다릅니다.

- **herdr 안** — herdr 자체 기능을 씁니다. `copy_mode`는 herdr 0.8.0에 있지만 기본 바인딩이 없어 [herdr 키바인딩](#herdr-설정)에서 직접 걸어 줍니다(이 저장소는 `prefix+[`와 `ctrl+alt+y`에 걸어 두었습니다). 스크롤백을 에디터로 열려면 `prefix+e`(`edit_scrollback`)입니다. herdr은 대체 화면에 그리므로 터미널 쪽 복사 기능은 패인 내용에 애초에 닿지 않습니다
- **herdr 밖** — 마우스로 선택하면 자동 복사됩니다(`copy-on-select` 기본 켜짐). 선택 후 `shift+방향키`로 범위 조정, `cmd+f` 검색, `cmd+a` 전체 선택. 화면을 파일로 떠서 nvim으로 보려면 `cmd+shift+j`(임시 파일 경로가 프롬프트에 붙여넣어짐) 후 `nvim <경로>`

### 설정 변경 방법

심링크이므로 어느 쪽을 고쳐도 같은 파일입니다. 저장소에서 고치는 쪽을 권장합니다.

```bash
$EDITOR ghostty/config.ghostty
ghostty +validate-config            # 문법 검증 (./install도 Ghostty 단계 끝에서 실행)
ghostty +show-config                # 실제 적용될 값 (테마가 색으로 풀린 결과까지)
ghostty +show-face --string="한글A"  # 코드포인트별로 어떤 폰트가 쓰이는지
git diff ghostty/config.ghostty
```

실행 중인 Ghostty에는 **`cmd+shift+,`**(Reload Config)로 재시작 없이 반영됩니다.
기본값 전체는 `ghostty +show-config --default --docs`(634줄, 주석 포함)로 확인하세요.
저장소에는 기본값과 다른 항목을 둡니다 — 위에서 밝힌 이식 대조용 세 줄만 예외입니다.
`ghostty +show-config`는 **기본값과 다른 항목만** 출력하므로, 어떤 줄이 실제로 효과가 있는지 확인하는 데 그대로 쓸 수 있습니다.

`./install`의 Ghostty 검증은 보장이 아니라 경고입니다. `ghostty`가 PATH에 있을 때만 실행되고(Ghostty.app 안의 바이너리라 앱 셸 통합이 넣어 줍니다), 검증이 실패해도 설치는 계속됩니다.

## herdr 설정

[herdr](https://herdr.dev)는 코딩 에이전트용 터미널 워크스페이스 매니저입니다.
이 저장소는 `herdr/config.toml` 하나만 관리하며, `./install`이 이를 `~/.config/herdr/config.toml`로 심링크합니다.

```bash
brew install herdr   # homebrew/core
```

### 디렉토리 전체가 아니라 파일 하나만 링크하는 이유

`~/.config/herdr`에는 설정 외에 herdr이 직접 만드는 런타임 파일이 함께 들어갑니다.

```
~/.config/herdr/
├── config.toml        # ← 저장소가 관리 (심링크)
├── session.json       # 런타임 상태 (레이아웃/탭/패인)
├── herdr-server.log   # 로그
├── herdr.sock         # 유닉스 소켓
└── release-notes.json
```

디렉토리를 통째로 링크하면 이 상태 파일들이 저장소로 흘러들어오므로, `config.toml`만 개별 심링크합니다.

### 설정 변경 방법

심링크이므로 어느 쪽을 고쳐도 같은 파일입니다. 저장소에서 고치는 쪽을 권장합니다.

```bash
$EDITOR herdr/config.toml
herdr config check          # 문법·키바인딩 검증
herdr server reload-config  # 실행 중인 서버에 재시작 없이 반영
git diff herdr/config.toml
```

기본값 전체를 확인하려면 `herdr --default-config`를 실행하세요(324줄). 저장소에는 기본값과 다른 항목만 둡니다.

### 현재 커스터마이징 요약

- **prefix-free 키바인딩**: 각 액션에 `prefix+키`(herdr 기본값)와 `ctrl+alt+키`(prefix 없이 바로) 두 가지를 등록
- **pane**: `ctrl+alt+h/j/k/l` 이동, `ctrl+alt+v` 세로 분할, `ctrl+alt+shift+v` 가로 분할, `ctrl+alt+x` 닫기
- **tab(가로축)**: `ctrl+alt+;` / `ctrl+alt+'` 로 이전/다음 — HHKB의 `Fn+[;'/` 방향키 위치를 Fn 없이 그대로 사용
- **workspace(세로축)**: `ctrl+alt+[` / `ctrl+alt+/` 로 이전/다음
- **pane**: `ctrl+alt+o` 로 직전 패인 토글 (o = other)
- **복사 모드**: `prefix+[` / `ctrl+alt+y` (`copy_mode`) — herdr에 액션은 있으나 기본 바인딩이 없어 직접 등록. iTerm2의 `Cmd+Shift+C` 대체이며, 패인 내용은 대체 화면에 그려지므로 터미널 쪽 복사 기능으로는 닿지 않습니다. 스크롤백을 에디터로 여는 `edit_scrollback`은 기본값 `prefix+e` 그대로
- `switch_ascii_input_source_in_prefix = true`: prefix 진입 시 영문 입력으로 자동 전환 (한글 입력 중 단축키 오작동 방지)
- `reveal_hidden_cursor_for_cjk_ime = true`: 한글 후보창이 커서를 따라오게 함 (아래 참고)
- `[ui.toast] delivery = "terminal"`: 백그라운드 에이전트 알림을 바깥 터미널의 데스크톱 알림으로
- 사운드 비활성화, 패인 테두리의 에이전트 라벨 숨김, 탭이 하나면 탭 바 숨김

### 한글 입력 (CJK IME)

Claude Code나 codex 같은 TUI는 커서를 직접 그립니다. 그러면 macOS 입력기가 커서 위치를 놓쳐
**한글 후보창이 엉뚱한 위치에 뜹니다.** herdr에는 이를 위한 옵션이 있습니다.

```toml
[experimental]
reveal_hidden_cursor_for_cjk_ime = true
cjk_ime_agents = ["claude", "codex", "opencode", "gemini"]
```

트레이드오프는 **커서를 숨기고 대체 커서를 그리지 않는 앱(vim 노멀 모드 등)에서 커서가 하나 더
보이는 것**입니다. `cjk_ime_agents` 허용 목록을 쓰면 감지된 에이전트 패인에만 적용되므로 vim은
영향을 받지 않습니다. 목록을 비우면 모든 패인에 적용됩니다.

허용되는 이름: `pi`, `claude`, `codex`, `gemini`, `cursor`, `devin`, `cline`, `opencode`,
`copilot`, `kimi`, `kiro`, `droid`, `amp`, `grok`, `hermes`, `kilo`, `qodercli`, `qoder`.
**유효한 이름이 하나도 없으면 이 기능은 아예 적용되지 않으므로** 오타에 주의하세요.

`switch_ascii_input_source_in_prefix`는 별개입니다. prefix 진입 시 입력 소스를 ASCII로 바꿔
한글 입력 중에도 prefix 커맨드가 먹히게 하는 것이고, direct chord(`ctrl+alt+*`)에는 적용되지
않습니다(문자 입력이 아니라 그대로 전달됨).

### 알림

기본값은 `[ui.toast] delivery = "off"`입니다. 소리까지 끄면 백그라운드 워크스페이스의 에이전트가
끝나거나 입력을 요구해도 **아무 신호가 없습니다.**

| 값 | 동작 |
| --- | --- |
| `"terminal"` | 바깥 터미널에 데스크톱 알림 요청(OSC 9/777) — 그 터미널의 알림 권한을 그대로 사용. Ghostty는 `desktop-notifications`가 기본 켜짐이지만 macOS 알림 권한은 앱별이라 Ghostty.app에 따로 허용해야 합니다 |
| `"herdr"` | 인앱 토스트 — herdr 화면을 보고 있을 때만 보이지만 확실히 동작 |
| `"system"` | OS 알림 서비스 직접 호출 |
| `"off"` | 비활성 (기본값) |

`"terminal"`로 두었습니다. 알림이 보이지 않으면 iTerm2의 알림 권한(시스템 설정 → 알림)을
확인하거나 `"herdr"`로 바꾸세요.

`ctrl+alt` 계열을 쓰는 이유는 iTerm2 / Neovim / macOS 기본 단축키와 충돌하지 않기 때문입니다
([공식 문서](https://herdr.dev/docs/keyboard/#going-prefix-free)).

`ctrl+alt+minus`는 터미널에 따라 전달이 불안정해서 가로 분할만 `ctrl+alt+shift+v`로 두었습니다.

### iTerm2 키 설정 (필수)

> **Ghostty에서는 이 절이 필요 없습니다.** kitty keyboard protocol을 기본 지원하므로 아래 문제가 발생하지
> 않고, 필요한 설정은 [Ghostty 설정](#ghostty-설정)이 이미 갖고 있는 `macos-option-as-alt = true` 하나뿐입니다.
> 화살표 키 리맵(아래 Key Bindings 표)도 Ghostty에서는 불필요합니다.

**iTerm2 설정을 맞추지 않으면 이 저장소의 prefix-free 단축키 상당수가 조용히 동작하지 않습니다.**
바인딩이 잘못된 게 아니라 iTerm2가 키를 herdr에 전달하지 못하는 것이므로, 오류 메시지도 나오지 않습니다.

#### 왜 필요한가

herdr은 실행될 때 바깥 터미널에 **keyboard enhancement(kitty keyboard protocol)** 를 요청하고,
지원되지 않으면 legacy 인코딩으로 떨어집니다(`src/pane/kitty_keyboard.rs`, `TerminalKey` 인코딩의 `Legacy`/`Kitty` 구분).
legacy 인코딩에서는 아래 키들이 **바이트 수준에서 표현 자체가 불가능**합니다.

| 바인딩 | legacy에서 안 되는 이유 |
| --- | --- |
| `ctrl+alt+;` `ctrl+alt+'` | `Ctrl`+구두점에 대응하는 제어문자가 없음 |
| `ctrl+alt+1..9` | `Ctrl`+숫자에 대응하는 제어문자가 없음 |
| `ctrl+alt+shift+v` `…+shift+x/c/d` | `Ctrl+Shift+V`와 `Ctrl+V`가 둘 다 `0x16` — 구분 불가 |

즉 **탭 전환(`ctrl+alt+;` `ctrl+alt+'`), 탭 번호 점프, shift 계열(가로 분할·탭 닫기·워크스페이스 생성/닫기)이 통째로 죽습니다.**
`ctrl+alt+h/j/k/l`이나 화살표 계열만 되고 나머지가 안 된다면 거의 확실히 이 문제입니다.

#### 설정 방법

아래 표의 Option Key 설정과 스크롤백 제한은 스크립트로 일괄 적용할 수 있습니다.

```bash
./script/iterm2-herdr-setup.sh --dry-run   # 무엇이 바뀌는지 확인
# iTerm2를 Cmd+Q로 완전히 종료한 뒤
./script/iterm2-herdr-setup.sh
```

**iTerm2가 실행 중이면 스크립트가 거부합니다.** 실행 중에 plist를 고치면 iTerm2가 종료할 때
메모리 상태로 덮어써서 변경이 사라질 수 있기 때문입니다. 스크립트는 `defaults export`/`import`로
왕복해 cfprefsd 캐시와 어긋나지 않게 하고, 마지막에 `killall cfprefsd`로 캐시를 비웁니다.

> **herdr을 iTerm2 안에서 쓰고 있다면 종료 순서에 주의하세요.** herdr 서버는 iTerm2의 자식
> 프로세스라(`iTerm2 → iTermServer → login → zsh → herdr → herdr server`) iTerm2를 종료하면
> herdr 세션과 그 안에서 돌던 에이전트가 함께 죽습니다. 실행 중인 작업을 먼저 정리하고 종료하세요.
> 종료 후에는 다른 터미널(Terminal.app 등)에서 위 스크립트를 실행하면 됩니다.

스크립트는 스크롤백도 함께 손봅니다. herdr은 대체 화면에 그리므로 **패인 내용은 iTerm2
스크롤백에 애초에 들어가지 않습니다** — 스크롤백은 herdr이 자체 관리합니다
(`advanced.scrollback_limit_bytes`, 기본 10MB/패인). 무제한 설정은 herdr 실행 전 셸 출력만
담으면서 메모리는 계속 늘어나므로 10,000줄로 제한합니다.

수동으로 하려면 iTerm2 **3.5 이상**에서(`iTerm2 → About iTerm2`) **Settings → Profiles → Keys → General**입니다.

| 항목 | 값 | 이유 |
| --- | --- | --- |
| Left Option Key | `Esc+` | `Normal`이면 Option이 문자 조합(´, ¨)으로 소비되어 alt 계열이 전달되지 않음 |
| Right Option Key | `Esc+` | 위와 동일 |
| Apps can change how keys are reported | **켬** (기본값) | 꺼져 있으면 herdr이 kitty 프로토콜을 켤 수 없어 legacy로 떨어짐 |
| Report modifiers using CSI u | **끔** (기본값) | iTerm2 공식 문서가 구식이라 권장하지 않는 옵션. 켜면 `\|`, `>` 입력이 Esc처럼 동작하는 부작용이 있음 |

`Meta`는 상위 비트를 세우는 옛 방식이라 쓰지 마세요. `Esc+`가 표준입니다.

> **주의: 이 설정은 프로파일별입니다.** 프로파일을 여러 개 쓴다면 **herdr을 띄우는 프로파일**에 적용해야 합니다.
> 기본 프로파일이 무엇인지는 Settings → Profiles 목록에서 확인하거나 아래로 GUID를 대조하세요.
>
> ```bash
> /usr/libexec/PlistBuddy -c "Print :'Default Bookmark Guid'" ~/Library/Preferences/com.googlecode.iterm2.plist
> ```

#### 화살표 키 매핑 (Key Bindings)

`Option Key Sends = Esc+`만 설정하면 `ctrl+alt+↑`가 `ESC` + `ESC [1;5A`(esc 접두 + ctrl+↑)로 전달되어
herdr이 이를 `ctrl+alt+up`으로 보지 못합니다. **Settings → Profiles → Keys → Key Bindings**에 아래 4개를 추가하세요.

| 조합 | Action | Esc+ 뒤에 넣을 값 | 최종 전송 바이트 |
| --- | --- | --- | --- |
| `^⌥↑` | Send Escape Sequence | `[1;7A` | `ESC [1;7A` |
| `^⌥↓` | Send Escape Sequence | `[1;7B` | `ESC [1;7B` |
| `^⌥←` | Send Escape Sequence | `[1;7D` | `ESC [1;7D` |
| `^⌥→` | Send Escape Sequence | `[1;7C` | `ESC [1;7C` |

수식자 파라미터 `7`은 `1 + alt(2) + ctrl(4)`로, ctrl+alt+화살표의 표준 인코딩입니다.
kitty 프로토콜이 켜져 있으면 iTerm2가 알아서 같은 시퀀스를 보내므로 이 매핑은 중복이지만,
**프로토콜이 꺼진 상황(tmux 경유, 원격 접속, 위 옵션이 꺼진 프로파일)에서도 화살표 계열이 살아 있게 해주는 안전망**이라 남겨 둡니다.

> **Key Bindings는 kitty 프로토콜보다 우선합니다.** 여기에 등록한 조합은 프로토콜이 켜져 있어도
> 등록한 바이트가 그대로 나갑니다. 그래서 `ctrl+alt+;`처럼 legacy 표현이 없는 키는 여기에 넣지 마세요
> (넣으려면 CSI u 시퀀스를 직접 작성해야 하고, 그 순간 프로토콜의 이점이 사라집니다).

현재 등록 상태는 아래로 확인할 수 있습니다.

```bash
python3 - <<'PY'
import plistlib, pathlib, os
p = plistlib.loads(pathlib.Path(os.path.expanduser(
    "~/Library/Preferences/com.googlecode.iterm2.plist")).read_bytes())
for b in p.get("New Bookmarks", []):
    if b.get("Guid") != p.get("Default Bookmark Guid"):
        continue
    print("profile:", b.get("Name"), "| Option Key Sends:", b.get("Option Key Sends"), "(2=Esc+)")
    for combo, act in sorted(b.get("Keyboard Map", {}).items()):
        print(f"  {combo}: action={act.get('Action')} text={act.get('Text')!r}")
PY
```

이 매핑은 iTerm2 plist에 저장되므로 **이 저장소가 공유하지 않습니다.** 새 장비에서는 위 표대로 직접 등록해야 합니다.

#### 실제로 전달되는지 확인

kitty 프로토콜을 수동으로 켠 상태에서 키를 눌러 봅니다.

```bash
printf '\033[>1u'   # kitty keyboard protocol 켜기 (스택에 push)
cat -v              # 키를 눌러 확인, Ctrl-C로 종료
printf '\033[<u'    # 반드시 원복 (스택에서 pop)
```

- `ctrl+alt+;` → `^[[59;7u` 같은 **CSI u 시퀀스**가 보이면 정상 (`59`=`;`의 코드포인트, `7`=ctrl+alt)
- 아무것도 안 나오거나 `^[;`만 나오면 프로토콜이 켜지지 않은 것 → 위 표의 "Apps can change how keys are reported" 확인
- `´`, `¨` 같은 문자가 나오면 Option Key가 `Normal`인 것 → `Esc+`로 변경

마지막 `printf '\033[<u'`를 빼먹으면 해당 셸이 kitty 모드에 남아 다른 프로그램의 키 입력이 이상해질 수 있습니다.

#### 단축키가 여전히 안 먹을 때 — 어느 계층이 가로챘는지

herdr 공식 문서의 표현대로, 직접 chord가 아무것도 하지 않으면 herdr이 보기 전에 누군가 이미 삼킨 것입니다.
바깥쪽부터 순서대로 확인하세요.

1. **macOS** — 시스템 설정 → 키보드 → 키보드 단축키
   (Mission Control이 쓰는 `ctrl+←/→/↑`는 Option이 없어서 `ctrl+alt+화살표`와 충돌하지 않지만, 직접 커스텀했다면 확인)
2. **iTerm2** — Settings → Keys → Key Bindings(전역), Settings → Profiles → Keys → Key Mappings(프로파일별)
3. **herdr** — `herdr config check`
4. **패인 안에서 도는 프로그램** — 반대 방향 충돌입니다. herdr이 먼저 잡으므로, Neovim 등에 걸어둔 같은 `ctrl+alt+*` 매핑이 죽습니다

어느 계층이든 한쪽을 비워야 합니다. herdr 쪽을 바꾸겠다면 `herdr/config.toml`에서 해당 chord를 다른 것으로 교체하세요.

#### 한글 입력과 함께 쓸 때

`switch_ascii_input_source_in_prefix = true`가 켜져 있어 **prefix(`ctrl+b`) 진입 시** 자동으로 영문 입력으로 전환됩니다.
direct chord(`ctrl+alt+*`)는 문자 입력이 아니라 이 전환이 적용되지 않지만, 한글 입력 중에도 그대로 전달됩니다.
Neovim 쪽 한글 처리는 [한글 입력 지원 도구 설치](#한글-입력-지원-도구-설치)의 macism 설정을 참고하세요.

### 주의: herdr이 심링크를 덮어쓸 수 있음

herdr은 온보딩 완료 여부 등 일부 상태를 `config.toml`에 직접 기록하고, `herdr config reset-keys`는 이 파일을 다시 씁니다.
기록 방식에 따라 심링크가 일반 파일로 바뀔 수 있으니, 설정이 저장소에 반영되지 않는다면 확인하세요.

```bash
ls -l ~/.config/herdr/config.toml   # '-> .../config-osx/herdr/config.toml' 이어야 정상
```

일반 파일로 바뀌었다면 그 내용을 `herdr/config.toml`에 반영한 뒤 `./install`을 다시 실행하면 됩니다
(`./install`은 덮어쓰기 전에 `~/.config/backup_<타임스탬프>/herdr/`로 백업합니다).

## 문제 해결

### 플러그인 설치 오류

플러그인 설치 중 오류가 발생하면 다음 명령어를 실행해보세요:

```bash
rm -rf ~/.local/share/nvim/lazy
nvim --headless -c "Lazy! sync" -c "qa"   # bang이 있어야 완료를 기다린다
```

### 한글 입력 문제

한글 입력 관련 문제가 있다면 다음 사항을 확인하세요:

1. macism이 올바르게 설정되었는지 확인하세요 (Neovim 쪽 동작은 `nvim/lua/config/input-source.lua`가 정합니다.
   노멀 모드로 돌아올 때 영문으로 바꾸고, 글자를 넣는 중에는 포커스가 돌아와도 건드리지 않습니다):
   - 터미널에서 `macism` 명령어가 정상적으로 실행되는지 확인
   - 시스템 환경설정에서 macism에 대한 접근성 권한이 부여되었는지 확인
   - 시스템 환경설정에서 "이전 입력 소스 선택" 단축키가 활성화되어 있는지 확인

```bash
# macism 상태 확인
macism  # 현재 입력 방식 확인
macism com.apple.keylayout.ABC  # 영문 입력으로 전환
```

### 폰트 문제

아이콘이 제대로 표시되지 않는 경우 Nerd Font가 올바르게 설치되었는지 확인하고 터미널 에뮬레이터에서 해당 폰트를 선택했는지 확인하세요.

Ghostty에서는 어떤 코드포인트가 어느 폰트로 그려지는지 직접 확인할 수 있습니다.

```bash
ghostty +show-face --string="A한글"   # 코드포인트별 실제 폰트
ghostty +list-fonts | grep -i d2      # 설치 여부 (등폭 폰트만 나열됩니다)
```

증상별 원인:

| 증상 | 원인 |
| --- | --- |
| 한글이 명조체로 나온다 | D2Coding 미설치 → `brew install --cask font-d2coding` |
| 한글만 크기·굵기가 영문과 어긋난다 | 폴백이 비등폭 폰트로 잡힘 → [한글 폰트를 두 벌 지정하는 이유](#한글-폰트를-두-벌-지정하는-이유) |
| `ls`에서 한글 **파일명만** 낱자로 흩어진다 | NFD 조합형 자모 문제 — `font-family = Apple SD Gothic Neo` 줄이 빠졌는지 확인 |
| 아이콘이 두부(□)로 나온다 | Nerd Font 미설치 → `brew install --cask font-meslo-lg-nerd-font` |

폰트를 새로 설치했다면 Ghostty에서 `cmd+shift+,`(Reload Config)로 반영합니다.

## 디렉토리 구조

- `script/`: 유틸리티 스크립트 (`script/bin/`만 `~/bin`에 링크되어 전역 명령이 됩니다)
- `settings/`: 다양한 도구의 설정 파일
- `nvim/`: Neovim 설정 파일
- `zsh/`: prezto runcoms (`.zshrc`, `.zshenv`, `.zprofile`, `.zpreztorc`, `.zlogin`, `.zlogout`)
- `herdr/`: herdr 설정 파일 (`config.toml`)
- `ghostty/`: Ghostty 설정 파일 (`config.ghostty`)
- `sbt/`: SBT(Scala Build Tool) 설정
- `vscode/`: Cursor의 Vim 플러그인 설정 (`./install`이 다루지 않음 — 수동 복사)

## 라이선스

이 프로젝트는 MIT 라이선스 하에 배포됩니다.

## 기타 설정

### SBT 설정
Scala 빌드 도구 설정

### vscode/
디렉토리 이름과 달리 **Cursor의 Vim 플러그인 설정**입니다(`vscode/README.md` 참고).
`./install`이 다루지 않으므로 `settings.json` / `keybindings.json`을 Cursor 설정에 직접 붙여넣어야 합니다.
`settings.json`은 에디터·내장 터미널 폰트도 Ghostty와 같은 조합(`Meslo → D2Coding → Apple SD Gothic Neo`)으로 지정합니다.

### 설치 스크립트
`script/`는 성격이 다른 두 종류를 나눠 담습니다.

- **`script/bin/`**: 어디서나 이름으로 부르는 명령. `./install`이 `~/bin`에 심링크합니다
  (`~/bin`은 `zsh/.zprofile`이 PATH에 넣습니다. `brew shellenv`가 뒤에서 Homebrew 경로를 앞에 붙이므로
  같은 이름의 Homebrew 명령이 있으면 그쪽이 먼저 잡힙니다).
- **`script/` 최상위**: 이 저장소를 정비하는 1회성 스크립트. 전역 명령이 될 이유가 없어
  링크하지 않고 `./script/X` 로 직접 부릅니다.

새 스크립트를 추가할 때 전역 명령으로 쓸 것만 `script/bin/`에 두세요. 예전에는 `script/`
전체를 링크해서 `~/bin/install.sh` 같은 흔한 이름이 전역 명령이 되었고, `install.sh`의
`rm -f`가 덮어쓸 수 있는 `~/bin`의 이름 범위도 그만큼 넓었습니다.

**`script/` — 저장소 정비용 (`./script/X`)**

- `install.sh`: 디렉토리 트리를 대상 경로에 심링크하는 공용 설치기 (`_recursive_` 마커가 있으면 하위 디렉토리까지 재귀)
- `nvim-luals-check.sh`: `nvim/.luarc.json` 기준으로 Neovim 설정 Lua를 lua_ls로 정적 검사
- `iterm2-herdr-setup.sh`: herdr용 iTerm2 프로파일 설정 일괄 적용 (Option Key = Esc+, 스크롤백 제한)
- `zoxide-import-fasd.sh`: fasd 디렉토리 히스토리를 zoxide로 이관 (`./install`이 자동 호출, 마커로 한 번만)

**`script/bin` — 전역 명령 (`~/bin` 링크)**

- `vscode-diff`: 두 파일을 VS Code에서 비교 (`vscode-diff LOCAL REMOTE`)
- `vscode-merge`: VS Code에서 3-way 병합 (`vscode-merge BASE LOCAL REMOTE MERGED`)
- `pull`: 현재 디렉토리가 git 저장소면 그 저장소를, 아니면 하위 디렉토리(기본 2단계)를 훑어 발견한 저장소를 순회하며 `git pull`
  - 깊이는 인자나 `PULL_DEPTH`로 조절 (`pull 1`은 바로 아래만, `pull 3`은 3단계까지)
  - 저장소를 만나면 그 아래로는 내려가지 않음. `--recurse-submodules`가 따라가는 것은
    **상위 저장소에 등록된 submodule뿐**이므로, 등록되지 않은 독립 중첩 저장소
    (`vendor/inner/.git` 같은 것)는 갱신되지 않는다. 그런 저장소는 직접 들어가서 `pull`할 것
- `run-in-subdirs`: 하위 디렉토리마다 같은 명령을 한 번씩 실행 (여러 Rust 프로젝트 일괄 정리용)
  - `--only <경로>`로 그 파일이 있는 디렉토리만 고름 (`--only Cargo.toml`), `--depth N`으로 몇 단계까지 찾을지 조절
  - 마커가 있는 디렉토리를 만나면 그 아래로는 내려가지 않음 — cargo 워크스페이스는 루트에서 한 번만 돌면 됨
  - 하나가 실패해도 나머지는 계속 돌고, 끝에 실패한 디렉토리 목록과 종료 코드를 모아 보여 줌
  - 셸 문법(`&&`, `|`)은 해석하지 않음. 이으려면 `run-in-subdirs bash -c 'cargo clean && cargo update'`

  ```bash
  run-in-subdirs --dry-run --only Cargo.toml cargo clean   # 어디서 돌지 먼저 확인
  run-in-subdirs --only Cargo.toml cargo clean
  run-in-subdirs --only Cargo.toml cargo update            # Cargo.lock만 갱신
  run-in-subdirs --only Cargo.toml cargo upgrade           # Cargo.toml의 호환 버전 상향
  run-in-subdirs --only Cargo.toml cargo upgrade --incompatible   # semver 비호환까지
  ```

  `cargo upgrade`는 cargo-edit이 있어야 합니다: `cargo install cargo-edit`

**Git 비교·병합 — VS Code**

`vscode-diff`와 `vscode-merge` 스크립트로 VS Code의 비교·병합 기능을 실행합니다.
`./install`이 두 명령을 `~/bin`에 링크하며, 직접 사용할 수도 있습니다:

```bash
vscode-diff "before.txt" "after.txt"
vscode-merge "base.txt" "local.txt" "remote.txt" "merged.txt"
```

병합 인수는 **공통 원본 → 현재 파일 → 상대 파일 → 결과 파일** 순서입니다.
각 명령의 `--help`로 사용법을 확인할 수 있습니다.
스크립트가 VS Code 앱 경로와 `--wait` 옵션을 처리하므로 `code`가 PATH에 없어도 동작합니다.
Git과 SourceTree에서 쓰려면 아래 설정을 직접 실행합니다 (`./install`은 Git의 diff/merge 도구 설정을 바꾸지 않습니다).
`~/bin`이 PATH에 없는 GUI 앱에서도 실행되도록 `$HOME/bin` 경로를 지정합니다.

```bash
git config --global diff.tool vscode
git config --global merge.tool vscode
git config --global difftool.vscode.cmd '"$HOME/bin/vscode-diff" "$LOCAL" "$REMOTE"'
git config --global mergetool.vscode.cmd '"$HOME/bin/vscode-merge" "$BASE" "$LOCAL" "$REMOTE" "$MERGED"'
git config --global mergetool.vscode.trustExitCode false

# SourceTree가 이름으로 호출하는 도구도 동일하게 설정합니다.
git config --global difftool.sourcetree.cmd "$(git config --global difftool.vscode.cmd)"
git config --global mergetool.sourcetree.cmd "$(git config --global mergetool.vscode.cmd)"
git config --global mergetool.sourcetree.trustExitCode false
```

`git difftool` / `git mergetool`로 실행합니다. 저장 후 비교·병합 탭을 닫으면 Git으로 돌아옵니다.
`trustExitCode=false`(Git 기본값과 같지만 명시)이므로 Git은 종료 코드 대신 결과 파일의 수정 시각을 봅니다.
결과 파일이 바뀌지 않았으면 병합 성공 여부를 묻고, 저장만 해도 성공으로 처리하므로
충돌 마커가 남아 있는지는 저장 전에 직접 확인해야 합니다.
