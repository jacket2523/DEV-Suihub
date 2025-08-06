#[test_only]
module my_first_project::hello_world_tests {
    use my_first_project::hello_world::{Self, HelloWorld};
    use sui::test_scenario::{Self, Scenario};
    use sui::test_utils;

    #[test]
    fun test_new() {
        let scenario = test_scenario::begin(@0x1);
        {
            hello_world::new(test_scenario::ctx(&mut scenario));
        };
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            // Verify the object was created and shared
            assert!(test_utils::has_most_recent_for_sender<HelloWorld>(&scenario), 0);
        };
        test_scenario::end(scenario);
    }

    #[test]
    fun test_get_message() {
        let scenario = test_scenario::begin(@0x1);
        {
            hello_world::new(test_scenario::ctx(&mut scenario));
        };
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let hello_world = test_utils::take_immutable_from_sender<HelloWorld>(&scenario);
            let message = hello_world::get_message(&hello_world);
            assert!(message == &string::utf8(b"Hello, SUI Move World!"), 0);
            test_utils::return_immutable_to_sender(&scenario, hello_world);
        };
        test_scenario::end(scenario);
    }
} 