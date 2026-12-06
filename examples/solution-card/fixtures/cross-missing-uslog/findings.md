# Findings (fixture: cross-missing-uslog)

- [correct:c4] 用户纠正：跨层缺 uslog 锚示例
- [solution-card:c4] 纠正 c4 跨层缺裁决锚
  - 候选1@约束/真源层 | 修改设定一处 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 重写产物 | 改动面=1文件/200行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1(最小改动面)
