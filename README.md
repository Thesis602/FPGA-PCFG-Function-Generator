# FPGA PC 기반 Function Generator (PCFG)

고급 디지털 회로설계 수업에서 진행한 FPGA 기반 PC Function Generator 팀 프로젝트 정리본입니다.

이 저장소는 전체 Vivado 프로젝트를 그대로 올린 것이 아니라, 포트폴리오 검토용으로 최종 VHDL 소스, 제약 파일, testbench, 설계 문서를 선별해 정리한 것입니다.

## 프로젝트 개요

PC에서 FPGA로 명령과 데이터를 전달하고, FPGA 내부에서 RAM, ADC/DAC, 8254 clock divider, decimation filter를 제어해 PC 기반 function generator 동작을 구현하는 과제입니다.

핵심은 단순 모듈 구현보다 다음 흐름을 하드웨어 상태 기계로 연결하는 것이었습니다.

- PC/USB-FPGA 인터페이스 주소 디코딩
- RAM0/RAM1 read/write 및 RAM 간 data transfer
- AD/DA data path 제어
- 8254 기반 clock setting
- FIR 기반 decimation filter
- controller FSM 기반 mode 전환과 enable/reset/write/read 제어
- testbench 기반 동작 검증 및 수정

## 개발 환경

| 항목 | 내용 |
| --- | --- |
| Language | VHDL |
| Tool | Xilinx Vivado |
| Target | FPGA 기반 PC-USB-FPGA 실험 환경 |
| 주요 블록 | Controller FSM, address decoder, RAM, ADC/DAC path, 8254 clock divider, decimation filter |
| 검증 | VHDL testbench, Vivado simulation |

## 주요 동작 모드

| Mode | Address | 역할 |
| --- | --- | --- |
| System Clock Setting | `0x140` ~ `0x143` | 8254 clock divider 설정 |
| Software Reset | `0x120` | 내부 상태 및 counter reset |
| PC RAM0 Mode | `0x170` | PC와 RAM0 간 read/write |
| PC RAM1 Mode | `0x171` | PC와 RAM1 간 read/write |
| Data Transfer Mode | `0x172` | RAM0 데이터를 RAM1로 이동 |
| DA Mode | `0x160`, `0x161` | RAM1 데이터를 DA RAM/DAC 출력 경로로 전달 |
| AD Mode | `0x162` | ADC 입력 데이터를 AD RAM을 거쳐 RAM0로 저장 |
| Decimation Mode | `0x180` | RAM0 데이터를 FIR filter/4x decimation 후 RAM1로 저장 |

## 저장소 구조

```text
.
├── constraints/
│   └── pcfg2019_constraints.xdc
├── docs/
│   ├── architecture.md
│   ├── modes.md
│   └── verification.md
├── sim/
│   └── tb_pcfg.vhd
└── src/
    ├── pcfg_top.vhd
    ├── controller.vhd
    ├── add_decoder.vhd
    ├── dec_filter.vhd
    ├── top_8254.vhd
    ├── tw_8254_cnt.vhd
    └── ...
```

## 설계 포인트

### 1. Address 기반 mode selection

`add_decoder.vhd`에서 PC가 전달하는 address를 mode select 신호로 변환합니다. 각 mode는 `controller.vhd`의 FSM으로 이어져 RAM, latch, counter, tri-state buffer, AD/DA 경로의 enable/reset/write/read 신호를 제어합니다.

### 2. Controller FSM 중심의 data path 제어

`controller.vhd`는 PC mode, transfer mode, AD/DA mode, decimation mode를 상태 단위로 분리합니다. 각 상태는 counter reset, RAM port 선택, latch enable, RAM write/read enable을 명확히 분리해 data path 충돌을 줄이는 구조입니다.

### 3. FIR decimation filter

`dec_filter.vhd`는 15-tap 계수와 multiplier IP를 사용해 FIR filter를 구성합니다. Decimation mode에서는 RAM0 입력을 filter 처리한 뒤 4개 중 1개 sample만 RAM1로 저장하는 흐름을 제어합니다.

### 4. Testbench 기반 수정

초기 검증 과정에서 decimation 상태 종료 조건, filter timing, 8254 clock divider 설정 문제가 발견되었습니다. testbench와 시연 결과를 기준으로 FSM과 filter 처리 흐름을 수정했습니다.

## 공개 범위와 주의

- 학부 팀 프로젝트 정리본이므로 전체 코드를 개인 단독 구현으로 주장하지 않습니다.
- 보고서, 학번, 팀원명, Vivado generated/cache/runs/bitstream 파일은 포함하지 않았습니다.
- Vivado IP core 생성물은 제외했습니다. `multi`, `RAM_s` 같은 IP block은 Vivado에서 별도 생성이 필요할 수 있습니다.
- 8254 clock divider 관련 블록은 과제 제공/참고 코드 기반 통합 가능성이 있어, 개인 단독 구현 범위로 과장하지 않습니다.
- 이 저장소는 포트폴리오 검토와 코드 구조 설명을 위한 정리본이며, 그대로 clone 후 즉시 bitstream 생성되는 완전한 Vivado project archive는 아닙니다.
