我已经在 world_map.gd 加了调试打印，用来定位问题。

  目前分析：我查了你的存档（save.json），状态是：                                                                         - map_position: l2_3（商店）
  - visited_nodes: ['l2_1', 'l2_2', 'l2_3']                                                                               - locked_nodes: ['l1_1', 'l3_1', 'l1_2', 'l3_2', 'l1_3']
  - l2_4 没被访问、没被锁定，且 l2_3 → l2_4 连接存在

  按代码逻辑，关商店后 l2_4 应该在 available_nodes 里，按钮应该可点，点击应该触发
  _on_node_selected("l2_4")。但你说不行，说明运行时有什么我看不到的东西在挡。

  需要你做的事：

  1. 在 Godot 编辑器里运行游戏（按 F5）
  2. 复现 bug：进商店 → 点"离开商店" → 点下个节点（l2_4 精英）
  3. 看 Godot 下方的输出面板（Output），复制所有 [DEBUG] 开头的行给我

  我加的调试会打印：
  - [DEBUG] _on_shop_close fired —— 商店是否真的关了
  - [DEBUG] _update_available_nodes: current=l2_3 available=[...] locked=[...] —— 下个节点有没有进可用列表
  - [DEBUG] button[l2_4] disabled=false ... —— 按钮是不是可点
  - [DEBUG] _on_node_selected called: l2_4 —— 点节点时有没有触发函数

  看到这些输出我就能定位是按钮没响应还是面板没显示，然后对症修。
