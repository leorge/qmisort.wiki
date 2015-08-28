1. -V r で毎回乱数をfloating演算しているか？確認
1. -A 3 で qsort_med3() を指定できるようにしたので、区画分割の分布を調べている記述があれば直す。
1. 擬似n乗根のプロジェクトを作る。

$ # get command options
$ (Debug/Sort -?; Release/Sort -?) | awk '$1~/^-/' | sort | uniq

