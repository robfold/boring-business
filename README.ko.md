# Boring Business

코딩 에이전트가 추측하지 않고 일할 수 있는 업무 앱용 Rails 8 보일러플레이트입니다.
프로세스와 DB가 하나씩이고, 첫날부터 로그인이 됩니다.
변경이 끝났는지는 명령 하나로 판정합니다.

[English](README.md)

## 들어 있는 것

| 영역 | 선택 |
|---|---|
| 프레임워크 | Rails 8.1, Ruby 3.4 |
| 화면 | Hotwire(Turbo, Stimulus), importmap, Tailwind CSS 4 |
| 데이터 | PostgreSQL 하나. Solid Queue·Solid Cache·Solid Cable도 PostgreSQL에 둡니다. Redis는 없습니다. |
| 계정 | Rails 로그인 생성기, 회원가입, 비밀번호 재설정 |
| 테스트 | Minitest, Capybara 시스템 테스트, `bin/ci` |
| 배포 | Kamal 2와 Thruster. PostgreSQL은 Kamal 액세서리(앱 옆에 같이 뜨는 컨테이너)로 띄웁니다. |
| 에이전트 | `AGENTS.md`: 명령, 기본값, 추가할 때의 조건, 피할 것 |

## 시작하기

Ruby 3.4.13, 실행 중인 PostgreSQL, 시스템 테스트용 Chrome이 필요합니다.

```bash
git clone https://github.com/robfold/boring-business my-app
cd my-app
bin/setup
bin/dev
```

http://localhost:3000 을 열고 가입합니다.

## 변경 확인

```bash
bin/ci
```

이 명령은 준비, RuboCop, gem 취약점 검사, importmap 취약점 검사, Brakeman, 테스트, 시드, 시스템 테스트를 차례로 실행합니다.
모든 단계가 통과해야 변경이 끝난 것입니다.

## 앱 이름 바꾸기

앱 이름은 `BoringBusiness`입니다.
Git이 추적하는 모든 파일에서 네 가지 표기를 바꿉니다.
아래 예시는 이름을 `MyApp`으로 바꿉니다.

```bash
git grep -lz -e BoringBusiness -e boring_business -e BORING_BUSINESS -e "Boring Business" \
  | xargs -0 perl -pi -e 's/BoringBusiness/MyApp/g; s/boring_business/my_app/g; s/BORING_BUSINESS/MY_APP/g; s/Boring Business/My App/g'
bin/setup
```

## 배포

1. `bin/rails credentials:edit`를 한 번 실행합니다. 이 명령이 내 `config/master.key`와 `config/credentials.yml.enc`를 만듭니다. `.enc` 파일은 커밋합니다. 키 파일은 커밋하지 않습니다.
2. `config/deploy.yml`의 `servers`와 `accessories.db.host`에 서버 IP를 넣습니다.
3. 셸에서 `BORING_BUSINESS_DATABASE_PASSWORD`를 export합니다.
4. 처음 한 번은 `bin/kamal setup`을 실행합니다. 그 뒤 배포는 매번 `bin/kamal deploy`로 합니다.

실제 사용자가 로그인하기 전에 `AGENTS.md`의 "Before launch" 네 가지를 합니다.
SSL을 켜야 세션 쿠키에 `Secure` 표시가 붙습니다.
SMTP를 설정해야 비밀번호 재설정 메일이 나갑니다.
DB 백업을 서버 밖에 두고, 한 번은 실제로 복원해 봅니다.
`/up` 가동 확인과 오류 알림을 겁니다.
이 보일러플레이트가 일부러 받아들인 절충점은 같은 파일의 "Known tradeoffs"에 있습니다.

## 확인한 것

2026-12-07에 Ruby 3.4.13, Rails 8.1.4.1, PostgreSQL 17, Chrome 158로 확인했습니다.

- `bin/ci` 8단계가 모두 통과했습니다. 테스트 22개와 시스템 테스트 2개가 통과했습니다. RuboCop 위반, 취약한 gem, Brakeman 경고는 모두 0건이었습니다.
- 운영용 Docker 이미지를 `postgres:17` 컨테이너와 함께 띄웠습니다. `db:prepare`가 DB 4개를 모두 만들었습니다. HTTP로 가입하자 사용자 행이 저장됐습니다. Solid Queue는 Puma 안에서 돌았습니다.

확인하지 않은 것: 실제 서버에 `kamal deploy`를 실행하지 않았습니다.

## 출처

- [Rails 8.1 릴리스 노트](https://guides.rubyonrails.org/8_1_release_notes.html)
- [Kamal 문서](https://kamal-deploy.org/docs/installation/)
- [Rails 참고 앱](https://rubyonrails.org/docs/reference-apps): Campfire, Writebook, Fizzy. Rails다운 코드를 읽으려면 이 세 앱을 봅니다.
- [teamcapybara/capybara#2865](https://github.com/teamcapybara/capybara/issues/2865): `test/application_system_test_case.rb`가 세션 리셋을 고치는 이유입니다. 3.40.0 다음 Capybara 판에 수정이 들어가면 이 우회 코드를 지웁니다.

## 라이선스

MIT. [LICENSE](LICENSE)를 봅니다.
