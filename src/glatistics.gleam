import gleam/dynamic/decode

type ActiveTasksAll {
  ActiveTasksAll
}

@external(erlang, "erlang", "statistics")
fn get_active_tasks_all(in: ActiveTasksAll) -> List(Int)

/// refer to the docs for the [erlang statistics](https://www.erlang.org/doc/apps/erts/erlang.html#statistics/1)
/// function, specifially for active_tasks_all. Returns the amount
/// of processes and ports that are scheduled
pub fn active_tasks_all() {
  get_active_tasks_all(ActiveTasksAll)
}

type GarbageCollection {
  GarbageCollection
}

@external(erlang, "erlang", "statistics")
fn get_garbage_collection_stats(in: GarbageCollection) -> #(Int, Int, Int)

/// Returns a tuple: #(number of gc's, words reclaimed). For more info
/// refer to the docs for the [erlang statistics](https://www.erlang.org/doc/apps/erts/erlang.html#statistics/1)
/// function.
pub fn garbage_collection() -> #(Int, Int) {
  let #(number_of_gcs, words_reclaimed, _) =
    get_garbage_collection_stats(GarbageCollection)
  #(number_of_gcs, words_reclaimed)
}

type SchedulerWallTime {
  SchedulerWallTime
}

@external(erlang, "erlang", "system_flag")
fn enable_or_disable_scheduler_wall_time(
  in: SchedulerWallTime,
  enable: Bool,
) -> Bool

/// Enable or disable scheduler wall time so that it may be measured using stats
pub fn enable_scheduler_wall_time(set enabled: Bool) -> Bool {
  enable_or_disable_scheduler_wall_time(SchedulerWallTime, enabled)
}

@external(erlang, "erlang", "statistics")
fn get_scheduler_wall_time_stats(in: SchedulerWallTime) -> decode.Dynamic

/// Returns a list of tuples: #(scheduler_id, active_time, total time).
/// Refer to the documentation for [erlang statistics](https://www.erlang.org/doc/apps/erts/erlang.html#statistics/1)
/// Make sure enable_scheduler_wall_time has been called first, or this will panic.
pub fn scheduler_wall_time() {
  let decoder = {
    let tuple_decoder = {
      use scheduler_id <- decode.field(0, decode.int)
      use scheduler_active_time <- decode.field(1, decode.int)
      use scheduler_total_time <- decode.field(2, decode.int)

      decode.success(#(
        scheduler_id,
        scheduler_active_time,
        scheduler_total_time,
      ))
    }

    decode.list(tuple_decoder)
  }

  let dyn = get_scheduler_wall_time_stats(SchedulerWallTime)
  let assert Ok(list) = decode.run(dyn, decoder)
    as "Tried to call erlang:statistics(scheduler_wall_time) without enabling it first"

  list
}

pub type MemoryType {
  Total
  Processes
  ProcessesUsed
  System
  Atom
  AtomUsed
  Binary
  Code
  Ets
}

/// Get the memory used by a certain part of the beam.
@external(erlang, "erlang", "memory")
pub fn memory(memory_type: MemoryType) -> Int
