# Modes

PCFG는 address에 따라 mode를 선택하고, controller FSM이 각 mode에 맞는 RAM/counter/data path를 제어합니다.

## Address Decoder

`src/add_decoder.vhd` 기준 address mapping은 다음과 같습니다.

| Mode | Address | Decoder bit | 설명 |
| --- | --- | --- | --- |
| 8254 setting | `0x140` ~ `0x143` | `cs(0)` | clock divider 설정 |
| PC RAM0 | `0x170` | `cs(1)` | RAM0 read/write |
| PC RAM1 | `0x171` | `cs(2)` | RAM1 read/write |
| Data transfer | `0x172` | `cs(3)` | RAM0 -> RAM1 |
| DA start | `0x160` | `cs(4)` | DA output 시작 |
| DA stop | `0x161` | `cs(5)` | DA output 정지 |
| AD mode | `0x162` | `cs(6)` | ADC input 저장 |
| Decimation | `0x180` | `cs(7)` | FIR/decimation 처리 |
| Software reset | `0x120` | `cs(8)` | reset |

## Mode별 핵심 흐름

### PC Mode

PC가 RAM0/RAM1에 데이터를 쓰거나 읽는 기본 경로입니다.

- write: input latch -> RAM write
- read: RAM read -> output latch -> tri-state buffer
- RAM0/RAM1별 독립 counter state 사용

### Data Transfer Mode

RAM0의 데이터를 RAM1로 복사합니다.

- RAM0 read counter와 RAM1 write counter를 함께 진행
- RAM0 입력 count 기준으로 transfer 종료 판단

### DA Mode

RAM1 데이터를 DA RAM으로 이동한 뒤 DAC 출력 경로로 전달합니다.

- RAM1 read
- DA RAM write/read
- DA latch enable
- DAC data/clock output

### AD Mode

ADC 입력 데이터를 AD RAM에 저장한 뒤 RAM0로 옮깁니다.

- ADC data latch
- AD RAM write
- AD RAM read -> RAM0 write

### Decimation Mode

RAM0 데이터를 FIR filter에 넣고 decimation 결과를 RAM1에 저장합니다.

- RAM0 read
- filter enable/reset 제어
- decimation write count 기준으로 RAM1 write enable 생성
- filter warm-up/ending timing을 고려해야 함

## 면접 설명 포인트

이 프로젝트는 "주소를 받아 기능을 실행했다"보다 "공유 data path에서 어떤 시점에 어떤 enable을 열고 닫았는가"를 설명하는 것이 중요합니다.

좋은 설명 흐름:

1. PC가 address를 전달한다.
2. address decoder가 mode select를 만든다.
3. controller FSM이 mode별 state로 진입한다.
4. state에 따라 RAM/counter/latch/filter/DA/AD enable을 제어한다.
5. testbench로 mode별 timing 문제를 확인하고 수정했다.
