/*
 * lolcore/game/resource/lol_json.cpp
 *
 * The parser of the JSON documents of the port.  See lol_json.h.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/resource/lol_json.h"

#include <cerrno>
#include <cstdio>
#include <cstdlib>
#include <cstring>

namespace lol {

const JSONValue *JSONValue::member(const std::string &name) const {
	if (_type != kObject)
		return nullptr;

	for (const auto &m : _members) {
		if (m.first == name)
			return m.second.get();
	}
	return nullptr;
}

/**
 * The parser of a document.
 *
 * It walks the text once and builds the tree of the values.  The text is
 * UTF-8: the strings of the tree hold the bytes of the document, with the
 * escapes of the document decoded.
 */
class JSONParser {
public:
	JSONParser(const char *data, size_t size) : _data(data), _size(size), _pos(0) {}

	/** Parse the whole document. The result is null when the document is not valid. */
	std::unique_ptr<JSONValue> parseDocument(std::string &error) {
		skipWhitespace();

		std::unique_ptr<JSONValue> root = parseValue(error);
		if (!root)
			return nullptr;

		skipWhitespace();
		if (_pos != _size) {
			error = fail("the document has text after the value");
			return nullptr;
		}
		return root;
	}

private:
	/** The deepest nesting the parser accepts; a document deeper than that is refused. */
	static const int kMaxDepth = 64;

	std::string fail(const char *what) {
		char buffer[64];
		snprintf(buffer, sizeof(buffer), " at the offset %zu", _pos);
		return std::string(what) + buffer;
	}

	void skipWhitespace() {
		while (_pos < _size) {
			const char c = _data[_pos];
			if (c == ' ' || c == '\t' || c == '\n' || c == '\r')
				++_pos;
			else
				break;
		}
	}

	bool atEnd() const { return _pos >= _size; }
	char peek() const { return _data[_pos]; }

	std::unique_ptr<JSONValue> parseValue(std::string &error, int depth = 0) {
		if (depth > kMaxDepth) {
			error = fail("the document is nested too deep");
			return nullptr;
		}

		if (atEnd()) {
			error = fail("the document ends where a value was expected");
			return nullptr;
		}

		switch (peek()) {
		case '{':
			return parseObject(error, depth);
		case '[':
			return parseArray(error, depth);
		case '"': {
			std::string text;
			if (!parseString(text, error))
				return nullptr;
			auto value = std::unique_ptr<JSONValue>(new JSONValue());
			value->_type = JSONValue::kString;
			value->_string = text;
			return value;
		}
		case 't':
		case 'f':
		case 'n':
			return parseLiteral(error);
		default:
			return parseNumber(error);
		}
	}

	std::unique_ptr<JSONValue> parseObject(std::string &error, int depth) {
		++_pos; // the brace

		auto value = std::unique_ptr<JSONValue>(new JSONValue());
		value->_type = JSONValue::kObject;

		skipWhitespace();
		if (!atEnd() && peek() == '}') {
			++_pos;
			return value;
		}

		while (true) {
			skipWhitespace();
			if (atEnd() || peek() != '"') {
				error = fail("a member of an object has no name");
				return nullptr;
			}

			std::string name;
			if (!parseString(name, error))
				return nullptr;

			skipWhitespace();
			if (atEnd() || peek() != ':') {
				error = fail("a member of an object has no value");
				return nullptr;
			}
			++_pos;

			skipWhitespace();
			std::unique_ptr<JSONValue> member = parseValue(error, depth + 1);
			if (!member)
				return nullptr;

			value->_members.emplace_back(name, std::move(member));

			skipWhitespace();
			if (atEnd()) {
				error = fail("the object is not closed");
				return nullptr;
			}
			if (peek() == ',') {
				++_pos;
				continue;
			}
			if (peek() == '}') {
				++_pos;
				return value;
			}
			error = fail("an object has a wrong separator");
			return nullptr;
		}
	}

	std::unique_ptr<JSONValue> parseArray(std::string &error, int depth) {
		++_pos; // the bracket

		auto value = std::unique_ptr<JSONValue>(new JSONValue());
		value->_type = JSONValue::kArray;

		skipWhitespace();
		if (!atEnd() && peek() == ']') {
			++_pos;
			return value;
		}

		while (true) {
			skipWhitespace();
			std::unique_ptr<JSONValue> item = parseValue(error, depth + 1);
			if (!item)
				return nullptr;

			value->_items.push_back(std::move(item));

			skipWhitespace();
			if (atEnd()) {
				error = fail("the array is not closed");
				return nullptr;
			}
			if (peek() == ',') {
				++_pos;
				continue;
			}
			if (peek() == ']') {
				++_pos;
				return value;
			}
			error = fail("an array has a wrong separator");
			return nullptr;
		}
	}

	bool parseString(std::string &out, std::string &error) {
		++_pos; // the quote
		out.clear();

		while (true) {
			if (atEnd()) {
				error = fail("the string is not closed");
				return false;
			}

			const unsigned char c = (unsigned char)_data[_pos++];
			if (c == '"')
				return true;

			if (c < 0x20) {
				error = fail("the string holds a control character");
				return false;
			}

			if (c != '\\') {
				out += (char)c;
				continue;
			}

			if (atEnd()) {
				error = fail("the escape is not finished");
				return false;
			}

			const char escape = _data[_pos++];
			switch (escape) {
			case '"': out += '"'; break;
			case '\\': out += '\\'; break;
			case '/': out += '/'; break;
			case 'b': out += '\b'; break;
			case 'f': out += '\f'; break;
			case 'n': out += '\n'; break;
			case 'r': out += '\r'; break;
			case 't': out += '\t'; break;
			case 'u': {
				uint32 code = 0;
				if (!parseHex4(code, error))
					return false;
				if (code >= 0xD800 && code <= 0xDBFF) {
					// the first half of a pair: the second half has to follow
					if (_pos + 1 >= _size || _data[_pos] != '\\' || _data[_pos + 1] != 'u') {
						error = fail("the escape of a character is not finished");
						return false;
					}
					_pos += 2;
					uint32 low = 0;
					if (!parseHex4(low, error))
						return false;
					if (low < 0xDC00 || low > 0xDFFF) {
						error = fail("the pair of a character is wrong");
						return false;
					}
					code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00);
				} else if (code >= 0xDC00 && code <= 0xDFFF) {
					error = fail("the second half of a pair stands alone");
					return false;
				}
				appendUTF8(out, code);
				break;
			}
			default:
				error = fail("the escape is unknown");
				return false;
			}
		}
	}

	bool parseHex4(uint32 &code, std::string &error) {
		if (_pos + 4 > _size) {
			error = fail("the escape of a character is too short");
			return false;
		}

		code = 0;
		for (int i = 0; i < 4; ++i) {
			const char c = _data[_pos++];
			code <<= 4;
			if (c >= '0' && c <= '9')
				code |= (uint32)(c - '0');
			else if (c >= 'a' && c <= 'f')
				code |= (uint32)(c - 'a' + 10);
			else if (c >= 'A' && c <= 'F')
				code |= (uint32)(c - 'A' + 10);
			else {
				error = fail("the escape of a character is not a hexadecimal number");
				return false;
			}
		}
		return true;
	}

	static void appendUTF8(std::string &out, uint32 code) {
		if (code < 0x80) {
			out += (char)code;
		} else if (code < 0x800) {
			out += (char)(0xC0 | (code >> 6));
			out += (char)(0x80 | (code & 0x3F));
		} else if (code < 0x10000) {
			out += (char)(0xE0 | (code >> 12));
			out += (char)(0x80 | ((code >> 6) & 0x3F));
			out += (char)(0x80 | (code & 0x3F));
		} else {
			out += (char)(0xF0 | (code >> 18));
			out += (char)(0x80 | ((code >> 12) & 0x3F));
			out += (char)(0x80 | ((code >> 6) & 0x3F));
			out += (char)(0x80 | (code & 0x3F));
		}
	}

	std::unique_ptr<JSONValue> parseLiteral(std::string &error) {
		const char *word = nullptr;
		if (peek() == 't')
			word = "true";
		else if (peek() == 'f')
			word = "false";
		else
			word = "null";

		const size_t length = strlen(word);
		if (_pos + length > _size || memcmp(_data + _pos, word, length) != 0) {
			error = fail("the word of the value is unknown");
			return nullptr;
		}
		_pos += length;

		auto value = std::unique_ptr<JSONValue>(new JSONValue());
		if (word[0] == 'n') {
			value->_type = JSONValue::kNull;
		} else {
			value->_type = JSONValue::kBool;
			value->_bool = (word[0] == 't');
		}
		return value;
	}

	std::unique_ptr<JSONValue> parseNumber(std::string &error) {
		const size_t start = _pos;
		bool isInteger = true;

		if (!atEnd() && peek() == '-')
			++_pos;

		if (atEnd() || peek() < '0' || peek() > '9') {
			error = fail("the number has no digits");
			return nullptr;
		}

		while (!atEnd() && peek() >= '0' && peek() <= '9')
			++_pos;

		if (!atEnd() && peek() == '.') {
			isInteger = false;
			++_pos;
			if (atEnd() || peek() < '0' || peek() > '9') {
				error = fail("the number has no digits after the point");
				return nullptr;
			}
			while (!atEnd() && peek() >= '0' && peek() <= '9')
				++_pos;
		}

		if (!atEnd() && (peek() == 'e' || peek() == 'E')) {
			isInteger = false;
			++_pos;
			if (!atEnd() && (peek() == '+' || peek() == '-'))
				++_pos;
			if (atEnd() || peek() < '0' || peek() > '9') {
				error = fail("the number has no digits in its exponent");
				return nullptr;
			}
			while (!atEnd() && peek() >= '0' && peek() <= '9')
				++_pos;
		}

		const std::string text(_data + start, _pos - start);

		auto value = std::unique_ptr<JSONValue>(new JSONValue());
		value->_type = JSONValue::kNumber;
		value->_number = strtod(text.c_str(), nullptr);
		value->_isInteger = false;
		if (isInteger) {
			errno = 0;
			char *end = nullptr;
			const long long integer = strtoll(text.c_str(), &end, 10);
			if (errno == 0 && end && *end == '\0') {
				value->_integer = integer;
				value->_isInteger = true;
			}
		}
		return value;
	}

	const char *_data;
	size_t _size;
	size_t _pos;
};

std::unique_ptr<JSONValue> JSONValue::parse(const char *data, size_t size, std::string &error) {
	error.clear();

	if (!data) {
		error = "there is no document";
		return nullptr;
	}

	JSONParser parser(data, size);
	return parser.parseDocument(error);
}

} // namespace lol
