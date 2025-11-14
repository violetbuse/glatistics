import glatistics
import gleam/list
import gleeunit

pub fn main() -> Nil {
  glatistics.enable_scheduler_wall_time(True)
  gleeunit.main()
}

// // gleeunit test functions end in `_test`
// pub fn hello_world_test() {
//   let name = "Joe"
//   let greeting = "Hello, " <> name <> "!"

//   assert greeting == "Hello, Joe!"
// }

pub fn active_tasks_all_test() {
  let active_tasks_all = glatistics.active_tasks_all()
  echo active_tasks_all
  assert active_tasks_all != []
}

pub fn garbage_collection_test() {
  let #(number_of_gcs, words_reclaimed) = glatistics.garbage_collection()
  echo #(number_of_gcs, words_reclaimed)
  assert number_of_gcs >= 0
  assert words_reclaimed >= 0
}

pub fn scheduler_wall_time_test() {
  let scheduler_info = glatistics.scheduler_wall_time()
  echo scheduler_info
  assert scheduler_info != []
}

pub fn memory_info_test() {
  let bytes = glatistics.memory(glatistics.Processes)
  echo bytes
  assert bytes >= 0
}
