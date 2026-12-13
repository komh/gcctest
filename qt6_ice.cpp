// g++ v15.3.0 ICE test
namespace std {
struct integral_constant {
  typedef integral_constant type;
};
template <bool> using __bool_constant = integral_constant;
template <typename _Tp> using decay_t = _Tp;
template <typename _Fn>
struct is_invocable : __bool_constant<true> {};
template <typename> int tuple_size_v;
template <typename _Tp, _Tp> using make_integer_sequence = _Tp;
template <int _Num>
using make_index_sequence = make_integer_sequence<int, _Num>;
template <unsigned, typename...> struct _Tuple_impl;
template <unsigned _Idx, typename _Head>
struct _Tuple_impl<_Idx, _Head> : _Head {};
template <typename... _Elements> struct tuple : _Tuple_impl<0, _Elements...> {};
template <typename... _Types>
constexpr int tuple_size_v<tuple<_Types...>> = sizeof...(_Types);
template <typename _Fn, typename _Tuple> void apply(_Fn, _Tuple) {
  using _Indices = make_index_sequence<tuple_size_v<_Tuple>>;
}
} // namespace std
struct QFuture {
  template <class Function> QFuture then(int *, Function) {}
};
template <class... Types>
using DecayedTuple = std::tuple<std::decay_t<Types>...>;
template <class Function> struct StoredFunctionCall {
  StoredFunctionCall(DecayedTuple<Function> _data) : data(_data) {
    auto invoke = [] {};
    apply(invoke, data);
  }
  DecayedTuple<Function> data;
  QFuture start(int);
};
template <typename...> struct NonPromiseTaskResolver;
template <typename Function, typename... Args>
struct NonPromiseTaskResolver<Function, Args...> {
  static auto run(DecayedTuple<Function> args, int startParameters) {
    return (new StoredFunctionCall(args))->start(startParameters);
  }
};
template <class...> struct TaskResolverHelper;
template <class Function, class... Args>
struct TaskResolverHelper<std::__bool_constant<true>, Function, Args...>
    : NonPromiseTaskResolver<Function> {};
template <class Function>
struct TaskResolver
    : TaskResolverHelper<
          typename std::is_invocable<std::decay_t<Function>>::type, Function> {
};
template <class Function> auto run(int *, Function f) {
  DecayedTuple<Function> tuple{f};
  return TaskResolver<std::decay_t<Function>>::run(tuple, {});
}
template <class Function> auto run(Function f) {
  int __trans_tmp_1;
  return run(&__trans_tmp_1, f);
}
int examples_context;
void examples() {
  QFuture future = future.then(&examples_context, [](int) {}) = run([] {});
}
