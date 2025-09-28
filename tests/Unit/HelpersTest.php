<?php

// The tests: It's broken after the refactor of the genreator
// Needs refactor here too

/**
 * usage
 * npm run test:php tests/Unit/HelpersTest.php
 * or
 * npm run test:php:single
 */
class HelpersTest extends WP_UnitTestCase
{

	/**
	 * Simplest WP test
	 */
	public function test_create_post() {
		// Crea un post
		$post_id = wp_insert_post(array(
				'post_title' => 'Test Post',
				'post_content' => 'This is a test post content.',
				'post_status' => 'publish',
				'post_author' => 1,
				'post_type' => 'post',
		));

		// Verifica que el post se creó correctamente (ID > 0)
		$this->assertGreaterThan(0, $post_id);

		// Obtiene el post para confirmar los datos
		$post = get_post($post_id);
		$this->assertEquals('Test Post', $post->post_title);
		$this->assertEquals('This is a test post content.', $post->post_content);
		$this->assertEquals('publish', $post->post_status);
	}
}
