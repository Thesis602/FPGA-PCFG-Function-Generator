# Architecture

이 프로젝트는 PC에서 들어온 address/data/control 신호를 FPGA 내부 data path로 연결하는 구조입니다.

## Top-level

`src/pcfg_top.vhd`가 전체 연결을 담당합니다.

- PC/USB-FPGA 측 address, command, read/write, output enable 신호 입력
- ADC input, DAC output, debug header/LED 연결
- address decoder, controller, RAM/counter/latch/mux/filter/8254 block 연결

## 주요 블록

| 블록 | 파일 | 역할 |
| --- | --- | --- |
| Top-level | `pcfg_top.vhd` | 전체 component wiring 및 외부 interface 연결 |
| Address Decoder | `add_decoder.vhd` | address를 mode select 신호로 변환 |
| Controller FSM | `controller.vhd` | mode별 상태 전환 및 enable/reset/read/write 제어 |
| Decimation Filter | `dec_filter.vhd` | FIR filter 및 decimation 출력 생성 |
| 8254 Clock Divider | `top_8254.vhd`, `tw_8254_cnt.vhd` | clock setting 및 divider output |
| Counter | `counter0.vhd`, `counter1.vhd`, `counter2.vhd` | RAM/decimation 주소 및 count 제어 |
| Latch | `lat0.vhd`, `lat1.vhd`, `lat2.vhd` | control/data 신호 timing 정렬 |
| Mux | `mux0.vhd`, `mux1.vhd` | mode별 data path 선택 |

## Data path 관점

이 설계는 하나의 기능을 조합논리로 직접 구현한 것이 아니라, 여러 mode가 같은 RAM/counter/data bus를 공유하는 구조입니다. 따라서 핵심은 다음입니다.

- 언제 RAM을 reset할 것인가
- 어느 port에서 read/write할 것인가
- PC read/write와 AD/DA/decimation 경로가 충돌하지 않게 어떻게 상태를 나눌 것인가
- filter output을 언제 RAM1에 기록할 것인가

## 설계상 중요한 점

FPGA 설계에서는 소프트웨어처럼 순차 함수 호출로 생각하면 data path 충돌을 놓치기 쉽습니다. 이 프로젝트에서는 mode address, FSM state, enable/reset 신호, counter 값을 함께 보고 동작을 판단해야 합니다.
