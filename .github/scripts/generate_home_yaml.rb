#!/usr/bin/env ruby
# frozen_string_literal: true

require 'yaml'

config = YAML.load_file('yaml/Custom_Clash_Full.yaml')
home = '🏠 家中 Clash'
direct_group = '🎯 全球直连'

# 转换器输出 MATCH,target 或 TYPE,condition,target[,option]。
rule_targets = config.fetch('rules').map do |rule|
  type, condition, target = rule.split(',', 4)
  type == 'MATCH' ? condition : target
end

config['proxies'] = [{ 'name' => home, 'type' => 'http', 'server' => '10.20.30.40', 'port' => 8080 }]
config['proxy-groups'] = config.fetch('proxy-groups').map do |group|
  name = group.fetch('name')
  next unless rule_targets.include?(name)

  proxies = case name
            when direct_group then ['DIRECT']
            when '🔒 固定代理端口' then [home]
            else
              choices = [home, 'DIRECT']
              choices.reverse! if ['DIRECT', direct_group].include?(group.fetch('proxies', []).first)
              choices
            end

  { 'name' => name, 'type' => 'select', 'proxies' => proxies }
end.compact

output = 'yaml/Custom_Clash_Home.yaml'
File.write(output, YAML.dump(config))
puts "Generated #{output}"
